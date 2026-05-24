import { common } from '@kit.AbilityKit';
import { router } from '@kit.ArkUI';
import { CategoryChip } from '../components/CategoryChip';
import { CustomInput } from '../components/CustomInput';
import { EmptyState } from '../components/EmptyState';
import { PrimaryButton } from '../components/PrimaryButton';
import { TaskCard } from '../components/TaskCard';
import { BackIconButton } from '../components/BackIconButton';
import { IconButton } from '../components/IconButton';
import { StudyTask } from '../models/StudyTask';
import { taskStore } from '../stores/TaskStore';
import {
  SF_COLOR_BACKGROUND,
  SF_COLOR_BORDER,
  SF_COLOR_CARD,
  SF_FONT_FAMILY_BODY,
  SF_FONT_FAMILY_DISPLAY,
  SF_COLOR_MUTED_SURFACE,
  SF_COLOR_PRIMARY_ACTION,
  SF_COLOR_PRIMARY_FOREGROUND,
  SF_COLOR_PRIMARY_TEXT,
  SF_COLOR_SECONDARY_TEXT,
  SF_FONT_META,
  SF_FONT_FAMILY_DISPLAY_ITALIC,
  SF_FONT_PAGE_TITLE,
  SF_FONT_SECTION_TITLE,
  SF_RADIUS_BASE,
  SF_SPACE_PAGE
} from '../theme/DesignTokens';

const TOP_CATEGORY_FILTERS: string[] = ['All', 'Homework', 'Study', 'Reading'];
const BOTTOM_CATEGORY_FILTERS: string[] = ['Personal', 'Exercise'];
const STATUS_FILTER_VALUES: string[] = ['all', 'active', 'completed', 'highPriority'];
const STATUS_FILTER_PANEL_WIDTH: number = 188;
const STATUS_FILTER_PANEL_TOP_OFFSET: number = 112;

@Entry
@Component
struct TaskListPage {
  @State allTasks: StudyTask[] = [];
  @State filteredTasks: StudyTask[] = [];
  @State activeTasks: StudyTask[] = [];
  @State completedTasks: StudyTask[] = [];
  @State searchText: string = '';
  @State selectedCategory: string = 'All';
  @State statusFilter: string = 'all';
  @State showStatusFilterMenu: boolean = false;

  aboutToAppear(): void {
    void this.loadAndRefreshTasks();
  }

  onPageShow(): void {
    void this.loadAndRefreshTasks();
  }

  private getAbilityContext(): common.UIAbilityContext {
    return getContext(this) as common.UIAbilityContext;
  }

  private async loadAndRefreshTasks(): Promise<void> {
    await taskStore.loadTasks(this.getAbilityContext());
    this.refreshTasks();
  }

  private refreshTasks(): void {
    const nextTasks = taskStore.getTasks().map((task: StudyTask) => this.createTaskSnapshot(task));
    this.allTasks = nextTasks;
    this.refreshFilteredTasks();
  }

  private refreshFilteredTasks(): void {
    const nextBaseFilteredTasks = this.filterTasks(this.allTasks);
    const nextDisplayTasks = this.applyStatusFilter(nextBaseFilteredTasks);
    this.filteredTasks = nextDisplayTasks;

    if (this.statusFilter === 'all') {
      this.activeTasks = nextDisplayTasks.filter((task: StudyTask) => task.status !== 'Completed');
      this.completedTasks = nextDisplayTasks.filter((task: StudyTask) => task.status === 'Completed');
      return;
    }

    this.activeTasks = [];
    this.completedTasks = [];
  }

  private async deleteTask(id: number): Promise<void> {
    await taskStore.deleteTask(id, this.getAbilityContext());
    this.refreshTasks();
  }

  private async toggleTaskStatus(id: number): Promise<void> {
    const task = await taskStore.toggleTaskStatus(id, this.getAbilityContext());
    if (task === undefined) {
      return;
    }
    this.refreshTasks();
  }

  private createTaskSnapshot(task: StudyTask): StudyTask {
    return new StudyTask(
      task.id,
      task.title,
      task.category,
      task.deadline,
      task.estimatedHours,
      task.importance,
      task.priority,
      task.status,
      task.notes,
      task.createdAt
    );
  }

  private selectCategory(category: string): void {
    this.selectedCategory = category;
    this.refreshFilteredTasks();
  }

  private toggleStatusFilterMenu(): void {
    this.showStatusFilterMenu = !this.showStatusFilterMenu;
  }

  private selectStatusFilter(filter: string): void {
    this.statusFilter = filter;
    this.showStatusFilterMenu = false;
    this.refreshFilteredTasks();
  }

  private handleSearchChange(value: string): void {
    this.searchText = value;
    this.refreshFilteredTasks();
  }

  private filterTasks(tasks: StudyTask[]): StudyTask[] {
    return tasks.filter((task: StudyTask) => {
      return this.matchesSelectedCategory(task.category) && this.matchesSearch(task);
    });
  }

  private matchesSelectedCategory(category: string): boolean {
    const selected = this.normalizeText(this.selectedCategory);
    if (selected === 'all') {
      return true;
    }

    const value = this.normalizeText(category);
    if (selected === 'homework') {
      return value === 'homework' || value === 'assignment' || value === 'project';
    }
    if (selected === 'study') {
      return value === 'study' || value === 'exam';
    }
    return value === selected;
  }

  private matchesSearch(task: StudyTask): boolean {
    const keyword = this.normalizeText(this.searchText);
    if (keyword.length === 0) {
      return true;
    }

    return this.normalizeText(task.title).includes(keyword) ||
      this.normalizeText(task.notes).includes(keyword) ||
      this.normalizeText(task.category).includes(keyword);
  }

  private normalizeText(value: string): string {
    return value.trim().toLowerCase();
  }

  private applyStatusFilter(tasks: StudyTask[]): StudyTask[] {
    if (this.statusFilter === 'active') {
      return tasks.filter((task: StudyTask) => task.status !== 'Completed');
    }
    if (this.statusFilter === 'completed') {
      return tasks.filter((task: StudyTask) => task.status === 'Completed');
    }
    if (this.statusFilter === 'highPriority') {
      return tasks.filter((task: StudyTask) => task.priority === 'High');
    }
    return tasks;
  }

  private getStatusFilterOptionLabel(filter: string): string {
    if (filter === 'active') {
      return 'Active';
    }
    if (filter === 'completed') {
      return 'Completed';
    }
    if (filter === 'highPriority') {
      return 'High Priority';
    }
    return 'All';
  }

  private isStatusFilterDefault(): boolean {
    return this.statusFilter === 'all';
  }

  private getFilterIconColor(): string {
    return this.isStatusFilterDefault() ? SF_COLOR_PRIMARY_TEXT : SF_COLOR_PRIMARY_ACTION;
  }

  private isStatusFilterSelected(filter: string): boolean {
    return this.statusFilter === filter;
  }

  private getActiveTaskCount(): number {
    let count = 0;
    this.allTasks.forEach((task: StudyTask) => {
      if (task.status !== 'Completed') {
        count++;
      }
    });
    return count;
  }

  private shouldShowGlobalEmptyState(): boolean {
    return this.allTasks.length === 0;
  }

  private shouldShowSearchEmptyState(): boolean {
    return this.allTasks.length > 0 &&
      this.normalizeText(this.searchText).length > 0 &&
      this.filteredTasks.length === 0;
  }

  private shouldShowCategoryEmptyState(): boolean {
    return this.allTasks.length > 0 &&
      this.normalizeText(this.searchText).length === 0 &&
      this.statusFilter === 'all' &&
      this.selectedCategory !== 'All' &&
      this.filteredTasks.length === 0;
  }

  private shouldShowStatusFilterEmptyState(): boolean {
    return this.allTasks.length > 0 &&
      this.normalizeText(this.searchText).length === 0 &&
      this.statusFilter !== 'all' &&
      this.filteredTasks.length === 0;
  }

  private shouldShowActiveEmptyState(): boolean {
    return this.filteredTasks.length > 0 && this.activeTasks.length === 0;
  }

  private shouldShowCompletedEmptyState(): boolean {
    return this.filteredTasks.length > 0 && this.completedTasks.length === 0;
  }

  private getStatusFilterEmptyTitle(): string {
    if (this.statusFilter === 'active') {
      return 'No active tasks';
    }
    if (this.statusFilter === 'completed') {
      return 'No completed tasks yet';
    }
    return 'No high-priority tasks';
  }

  private getStatusFilterEmptyMessage(): string {
    if (this.statusFilter === 'active') {
      return 'There are no active tasks in the current results.';
    }
    if (this.statusFilter === 'completed') {
      return 'Completed tasks will appear here after you finish them.';
    }
    return 'No tasks with High priority match the current filters.';
  }

  @Builder
  private buildStatusFilterButton() {
    IconButton({
      icon: 'filter',
      iconSize: 20,
      variant: 'outlined',
      selected: !this.isStatusFilterDefault(),
      onTap: () => {
        this.toggleStatusFilterMenu();
      }
    })
  }

  @Builder
  private buildStatusFilterOption(filter: string) {
    Button(this.getStatusFilterOptionLabel(filter))
      .width('100%')
      .height(40)
      .fontSize(SF_FONT_META)
      .fontWeight(FontWeight.Medium)
      .fontFamily(SF_FONT_FAMILY_BODY)
      .fontColor(this.isStatusFilterSelected(filter) ? SF_COLOR_PRIMARY_FOREGROUND : SF_COLOR_PRIMARY_TEXT)
      .backgroundColor(this.isStatusFilterSelected(filter) ? SF_COLOR_PRIMARY_ACTION : SF_COLOR_MUTED_SURFACE)
      .borderRadius(12)
      .onClick(() => {
        this.selectStatusFilter(filter);
      })
  }

  @Builder
  private buildStatusFilterOverlay() {
    Stack({ alignContent: Alignment.TopEnd }) {
      Column() {}
        .width('100%')
        .height('100%')
        .backgroundColor('#01000000')
        .onClick(() => {
          this.showStatusFilterMenu = false;
        })

      Column({ space: 8 }) {
        Text('Status')
          .fontSize(12)
          .fontFamily(SF_FONT_FAMILY_BODY)
          .fontColor(SF_COLOR_SECONDARY_TEXT)
          .width('100%')

        ForEach(STATUS_FILTER_VALUES, (filter: string) => {
          this.buildStatusFilterOption(filter)
        }, (filter: string) => filter)
      }
      .width(STATUS_FILTER_PANEL_WIDTH)
      .padding(12)
      .backgroundColor(SF_COLOR_CARD)
      .borderRadius(SF_RADIUS_BASE)
      .border({
        width: 1,
        color: SF_COLOR_BORDER
      })
      .shadow({
        radius: 16,
        color: '#14000000',
        offsetX: 0,
        offsetY: 8
      })
      .margin({
        top: STATUS_FILTER_PANEL_TOP_OFFSET,
        right: 0
      })
      .onClick(() => {})
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  private buildFlatTaskList(tasks: StudyTask[]) {
    Column({ space: 12 }) {
      ForEach(tasks, (task: StudyTask) => {
        this.buildTaskItem(task)
      }, (task: StudyTask) => task.id.toString())
    }
    .width('100%')
  }

  private openTaskDetail(taskId: number): void {
    router.pushUrl({
      url: 'pages/TaskDetailPage',
      params: {
        taskId: taskId
      }
    });
  }

  private navigateToDashboard(): void {
    router.replaceUrl({ url: 'pages/DashboardPage' });
  }

  @Builder
  private buildTaskItem(task: StudyTask) {
    TaskCard({
      task: task,
      completed: task.status === 'Completed',
      onOpen: () => {
        this.openTaskDetail(task.id);
      },
      onToggleStatus: () => {
        this.toggleTaskStatus(task.id);
      },
      onDelete: () => {
        this.deleteTask(task.id);
      }
    })
  }

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      Column({ space: 18 }) {
        Row({ space: 8 }) {
          BackIconButton({
            onTap: () => {
              this.navigateToDashboard();
            }
          })

          Column({ space: 4 }) {
            Text('My Tasks')
              .fontSize(SF_FONT_PAGE_TITLE)
              .fontFamily(SF_FONT_FAMILY_DISPLAY)
              .fontColor(SF_COLOR_PRIMARY_TEXT)

            Text(this.getActiveTaskCount().toString() + ' active tasks')
              .fontSize(SF_FONT_META)
              .fontFamily(SF_FONT_FAMILY_DISPLAY_ITALIC)
              .fontColor(SF_COLOR_SECONDARY_TEXT)
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start)
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)

        Row({ space: 10 }) {
          Column() {
            CustomInput({
              value: this.searchText,
              placeholder: 'Search tasks...',
              leadingIcon: 'search',
              onChange: (value: string) => {
                this.handleSearchChange(value);
              }
            })
          }
          .layoutWeight(1)

          this.buildStatusFilterButton()
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)

        Column({ space: 8 }) {
          Row({ space: 8 }) {
            ForEach(TOP_CATEGORY_FILTERS, (category: string) => {
              CategoryChip({
                label: category,
                isSelected: this.selectedCategory === category,
                onSelect: () => {
                  this.selectCategory(category);
                }
              })
            }, (category: string) => category)
          }
          .width('100%')

          Row({ space: 8 }) {
            ForEach(BOTTOM_CATEGORY_FILTERS, (category: string) => {
              CategoryChip({
                label: category,
                isSelected: this.selectedCategory === category,
                onSelect: () => {
                  this.selectCategory(category);
                }
              })
            }, (category: string) => category)
          }
          .width('100%')
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        Scroll() {
          Column({ space: 16 }) {
            if (this.shouldShowGlobalEmptyState()) {
              EmptyState({
                title: 'No tasks yet',
                message: 'Create your first study task to start tracking deadlines, workload, and progress.'
              })
            } else if (this.shouldShowSearchEmptyState()) {
              EmptyState({
                title: 'No matching tasks',
                message: 'Try a different keyword or clear your search to see available tasks.'
              })
            } else if (this.shouldShowCategoryEmptyState()) {
              EmptyState({
                title: 'No tasks in this category',
                message: 'Switch to another category to view tasks, or add a new one here.'
              })
            } else if (this.shouldShowStatusFilterEmptyState()) {
              EmptyState({
                title: this.getStatusFilterEmptyTitle(),
                message: this.getStatusFilterEmptyMessage()
              })
            } else {
              if (this.statusFilter === 'all') {
                Column({ space: 18 }) {
                  Column({ space: 10 }) {
                    Text('Active')
                      .fontSize(SF_FONT_SECTION_TITLE)
                      .fontWeight(FontWeight.Medium)
                      .fontFamily(SF_FONT_FAMILY_BODY)
                      .fontColor(SF_COLOR_SECONDARY_TEXT)

                    if (this.activeTasks.length > 0) {
                      this.buildFlatTaskList(this.activeTasks)
                    } else if (this.shouldShowActiveEmptyState()) {
                      EmptyState({
                        title: 'No active tasks',
                        message: 'All matching tasks are completed right now.',
                        compact: true
                      })
                    }
                  }
                  .width('100%')
                  .alignItems(HorizontalAlign.Start)

                  Column({ space: 10 }) {
                    Text('Completed')
                      .fontSize(SF_FONT_SECTION_TITLE)
                      .fontWeight(FontWeight.Medium)
                      .fontFamily(SF_FONT_FAMILY_BODY)
                      .fontColor(SF_COLOR_SECONDARY_TEXT)

                    if (this.completedTasks.length > 0) {
                      this.buildFlatTaskList(this.completedTasks)
                    } else if (this.shouldShowCompletedEmptyState()) {
                      EmptyState({
                        title: 'No completed tasks yet',
                        message: 'Completed tasks will appear here after you finish them.',
                        compact: true
                      })
                    }
                  }
                  .width('100%')
                  .alignItems(HorizontalAlign.Start)
                }
                .width('100%')
              } else {
                this.buildFlatTaskList(this.filteredTasks)
              }
            }

            Blank()
              .layoutWeight(1)
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .justifyContent(FlexAlign.Start)
          .padding({
            bottom: 16
          })
        }
        .layoutWeight(1)
        .width('100%')

        PrimaryButton({
          label: 'Add New Task',
          onAction: () => {
            router.pushUrl({
              url: 'pages/AddTaskPage',
              params: {
                mode: 'add'
              }
            });
          }
        })
      }
      .width('100%')
      .height('100%')
      .alignItems(HorizontalAlign.Start)

      if (this.showStatusFilterMenu) {
        this.buildStatusFilterOverlay()
      }
    }
    .width('100%')
    .height('100%')
    .padding(SF_SPACE_PAGE)
    .backgroundColor(SF_COLOR_BACKGROUND)
  }
}
