import { common } from '@kit.AbilityKit';
import { router } from '@kit.ArkUI';
import { CategoryChip } from '../components/CategoryChip';
import { CustomInput } from '../components/CustomInput';
import { EmptyState } from '../components/EmptyState';
import { PrimaryButton } from '../components/PrimaryButton';
import { TaskCard } from '../components/TaskCard';
import { BackIconButton } from '../components/BackIconButton';
import { IconButton } from '../components/IconButton';
import { AppIcon } from '../components/AppIcon';
import { StudyTask } from '../models/StudyTask';
import { taskStore } from '../stores/TaskStore';
import { applyWarmSystemBars } from '../utils/SystemBarColors';
import { parseDeadlineString } from '../utils/DeadlineRules';
import {
  SF_COLOR_BACKGROUND,
  SF_COLOR_BORDER,
  SF_COLOR_CARD,
  SF_COLOR_CARD_PRESSED,
  SF_FONT_FAMILY_BODY,
  SF_FONT_FAMILY_DISPLAY,
  SF_COLOR_MUTED_SURFACE,
  SF_COLOR_PRIMARY_ACTION,
  SF_COLOR_PRIMARY_FOREGROUND,
  SF_COLOR_PRIMARY_TEXT,
  SF_COLOR_SECONDARY_TEXT,
  SF_FONT_UI_CONTROL,
  SF_FONT_META,
  SF_FONT_FAMILY_DISPLAY_ITALIC,
  SF_FONT_PAGE_TITLE,
  SF_RADIUS_BASE,
  SF_SPACE_PAGE
} from '../theme/DesignTokens';

const TOP_CATEGORY_FILTERS: string[] = ['All', 'Homework', 'Study', 'Reading'];
const BOTTOM_CATEGORY_FILTERS: string[] = ['Personal', 'Exercise'];
const STATUS_FILTER_VALUES: string[] = ['all', 'active', 'completed', 'highPriority'];
const STATUS_FILTER_PANEL_WIDTH: number = 188;
const STATUS_FILTER_PANEL_TOP_OFFSET: number = 112;
const TASK_ACTION_PANEL_WIDTH: number = 168;
const TASK_ACTION_PANEL_TOP_OFFSET: number = 286;
const TASK_LIST_SETTLE_FADE_DURATION_MS: number = 360;

@Entry
@Component
struct TaskListPage {
  @State allTasks: StudyTask[] = [];
  @State visibleTasks: StudyTask[] = [];
  @State visibleTasksSignature: string = 'All||all';
  @State searchText: string = '';
  @State selectedCategory: string = 'All';
  @State statusFilter: string = 'all';
  @State showStatusFilterMenu: boolean = false;
  @State pressedStatusFilterItem: string = '';
  @State actionMenuTaskId: number = 0;
  @State pressedActionMenuItem: string = '';
  @State removingTaskId: number = 0;
  @State listSettling: boolean = false;

  aboutToAppear(): void {
    applyWarmSystemBars(this.getAbilityContext());
    void this.loadAndRefreshTasks();
  }

  onPageShow(): void {
    applyWarmSystemBars(this.getAbilityContext());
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
    this.replaceVisibleTasks(nextTasks, this.selectedCategory, this.searchText, this.statusFilter);
  }

  private async toggleTaskStatus(id: number): Promise<void> {
    const task = await taskStore.toggleTaskStatus(id, this.getAbilityContext());
    if (task === undefined) {
      return;
    }
    this.refreshTasksWithSettleFade();
  }

  private async deleteTask(id: number): Promise<void> {
    const deleted = await taskStore.deleteTask(id, this.getAbilityContext());
    if (!deleted) {
      return;
    }
    this.refreshTasksWithSettleFade();
  }

  private async deleteTaskAfterExit(id: number): Promise<void> {
    await this.deleteTask(id);
    this.removingTaskId = 0;
  }

  private async toggleTaskPinned(id: number): Promise<void> {
    const task = await taskStore.toggleTaskPinned(id, this.getAbilityContext());
    if (task === undefined) {
      return;
    }
    this.actionMenuTaskId = 0;
    this.refreshTasksWithSettleFade();
  }

  private refreshTasksWithSettleFade(): void {
    this.listSettling = true;
    animateTo({
      duration: TASK_LIST_SETTLE_FADE_DURATION_MS,
      curve: Curve.EaseInOut
    }, () => {
      this.refreshTasks();
      this.listSettling = false;
    });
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
      task.createdAt,
      task.pinned
    );
  }

  private selectCategory(category: string): void {
    if (this.selectedCategory === category) {
      return;
    }
    this.selectedCategory = category;
    this.replaceVisibleTasks(this.allTasks, category, this.searchText, this.statusFilter);
  }

  private toggleStatusFilterMenu(): void {
    this.showStatusFilterMenu = !this.showStatusFilterMenu;
    this.pressedStatusFilterItem = '';
  }

  private selectStatusFilter(filter: string): void {
    this.statusFilter = filter;
    this.showStatusFilterMenu = false;
    this.pressedStatusFilterItem = '';
    this.replaceVisibleTasks(this.allTasks, this.selectedCategory, this.searchText, filter);
  }

  private handleSearchChange(value: string): void {
    this.searchText = value;
    this.replaceVisibleTasks(this.allTasks, this.selectedCategory, value, this.statusFilter);
  }

  private getDisplayTasks(): StudyTask[] {
    return this.visibleTasks;
  }

  private replaceVisibleTasks(
    tasks: StudyTask[],
    selectedCategory: string,
    searchText: string,
    statusFilter: string
  ): void {
    const nextSignature = this.buildFilterSignature(selectedCategory, searchText, statusFilter);
    const nextTasks = this.computeFilteredTasks(tasks, selectedCategory, searchText, statusFilter);
    this.visibleTasks = nextTasks;
    this.visibleTasksSignature = nextSignature;
  }

  private computeFilteredTasks(
    tasks: StudyTask[],
    selectedCategory: string,
    searchText: string,
    statusFilter: string
  ): StudyTask[] {
    const nextBaseFilteredTasks = this.filterTasks(tasks, selectedCategory, searchText);
    return this.sortVisibleTasks(this.applyStatusFilter(nextBaseFilteredTasks, statusFilter), statusFilter);
  }

  private filterTasks(tasks: StudyTask[], selectedCategory: string, searchText: string): StudyTask[] {
    return tasks.filter((task: StudyTask) => {
      return this.matchesSelectedCategory(task.category, selectedCategory) &&
        this.matchesSearch(task, searchText);
    });
  }

  private matchesSelectedCategory(category: string, selectedCategory: string): boolean {
    const selected = this.normalizeText(selectedCategory);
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

  private matchesSearch(task: StudyTask, searchText: string): boolean {
    const keyword = this.normalizeText(searchText);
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

  private applyStatusFilter(tasks: StudyTask[], statusFilter: string): StudyTask[] {
    if (statusFilter === 'active') {
      return tasks.filter((task: StudyTask) => task.status !== 'Completed');
    }
    if (statusFilter === 'completed') {
      return tasks.filter((task: StudyTask) => task.status === 'Completed');
    }
    if (statusFilter === 'highPriority') {
      return tasks.filter((task: StudyTask) => task.priority === 'High');
    }
    return tasks;
  }

  private sortTasksByDeadline(tasks: StudyTask[]): StudyTask[] {
    return tasks.slice().sort((left: StudyTask, right: StudyTask) => this.compareTasksByDeadline(left, right));
  }

  private sortVisibleTasks(tasks: StudyTask[], statusFilter: string): StudyTask[] {
    return tasks.slice().sort((left: StudyTask, right: StudyTask) => {
      if (left.pinned !== right.pinned) {
        return left.pinned ? -1 : 1;
      }
      if (statusFilter !== 'all') {
        return this.compareTasksByDeadline(left, right);
      }
      const leftCompleted = left.status === 'Completed';
      const rightCompleted = right.status === 'Completed';
      if (leftCompleted !== rightCompleted) {
        return leftCompleted ? 1 : -1;
      }
      return this.compareTasksByDeadline(left, right);
    });
  }

  private compareTasksByDeadline(left: StudyTask, right: StudyTask): number {
    const leftDate = parseDeadlineString(left.deadline);
    const rightDate = parseDeadlineString(right.deadline);
    if (leftDate === undefined && rightDate === undefined) {
      return left.id - right.id;
    }
    if (leftDate === undefined) {
      return 1;
    }
    if (rightDate === undefined) {
      return -1;
    }

    const timeCompare = leftDate.getTime() - rightDate.getTime();
    if (timeCompare !== 0) {
      return timeCompare;
    }
    return left.id - right.id;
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
    const displayTasks = this.getDisplayTasks();
    return this.allTasks.length > 0 &&
      this.normalizeText(this.searchText).length > 0 &&
      displayTasks.length === 0;
  }

  private shouldShowCategoryEmptyState(): boolean {
    const displayTasks = this.getDisplayTasks();
    return this.allTasks.length > 0 &&
      this.normalizeText(this.searchText).length === 0 &&
      this.statusFilter === 'all' &&
      this.selectedCategory !== 'All' &&
      displayTasks.length === 0;
  }

  private shouldShowStatusFilterEmptyState(): boolean {
    const displayTasks = this.getDisplayTasks();
    return this.allTasks.length > 0 &&
      this.normalizeText(this.searchText).length === 0 &&
      this.statusFilter !== 'all' &&
      displayTasks.length === 0;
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
    Row({ space: 10 }) {
      Text(this.getStatusFilterOptionLabel(filter))
        .fontSize(SF_FONT_UI_CONTROL)
        .fontWeight(FontWeight.Medium)
        .fontFamily(SF_FONT_FAMILY_BODY)
        .fontColor(this.isStatusFilterSelected(filter) ? SF_COLOR_PRIMARY_ACTION : SF_COLOR_PRIMARY_TEXT)
    }
      .width('100%')
      .height(40)
      .padding({
        left: 8,
        right: 8
      })
      .alignItems(VerticalAlign.Center)
      .backgroundColor(this.pressedStatusFilterItem === filter ? SF_COLOR_CARD_PRESSED : SF_COLOR_CARD)
      .borderRadius(8)
      .onClick(() => {
        this.selectStatusFilter(filter);
      })
      .onTouch((event: TouchEvent) => {
        if (event.type === TouchType.Down) {
          this.pressedStatusFilterItem = filter;
        } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
          this.pressedStatusFilterItem = '';
        }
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
          this.pressedStatusFilterItem = '';
        })

      Column({ space: 2 }) {
        ForEach(STATUS_FILTER_VALUES, (filter: string) => {
          this.buildStatusFilterOption(filter)
        }, (filter: string) => filter)
      }
      .width(STATUS_FILTER_PANEL_WIDTH)
      .padding(8)
      .backgroundColor(SF_COLOR_CARD)
      .borderRadius(12)
      .shadow({
        radius: 12,
        color: '#16000000',
        offsetX: 0,
        offsetY: 6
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

  private getActionMenuTask(): StudyTask | undefined {
    return this.allTasks.find((task: StudyTask) => task.id === this.actionMenuTaskId);
  }

  private getActionMenuPinLabel(): string {
    const task = this.getActionMenuTask();
    if (task !== undefined && task.pinned) {
      return 'Unpin';
    }
    return 'Pin to Top';
  }

  private beginMenuDelete(): void {
    const task = this.getActionMenuTask();
    if (task === undefined) {
      this.actionMenuTaskId = 0;
      return;
    }
    this.removingTaskId = task.id;
    this.actionMenuTaskId = 0;
  }

  @Builder
  private buildTaskActionMenuItem(icon: string, label: string, isDanger: boolean, action: () => void) {
    Row({ space: 10 }) {
      if (icon.length > 0) {
        AppIcon({
          name: icon,
          iconSize: 16,
          tone: isDanger ? 'accent' : 'secondary'
        })
      }

      Text(label)
        .fontSize(SF_FONT_UI_CONTROL)
        .fontWeight(FontWeight.Medium)
        .fontFamily(SF_FONT_FAMILY_BODY)
        .fontColor(isDanger ? SF_COLOR_PRIMARY_ACTION : SF_COLOR_PRIMARY_TEXT)
    }
    .width('100%')
    .height(40)
    .padding({
      left: 8,
      right: 8
    })
    .alignItems(VerticalAlign.Center)
    .backgroundColor(this.pressedActionMenuItem === label ? SF_COLOR_CARD_PRESSED : SF_COLOR_CARD)
    .borderRadius(8)
    .onClick(() => {
      action();
    })
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        this.pressedActionMenuItem = label;
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        this.pressedActionMenuItem = '';
      }
    })
    .animation({
      duration: 120,
      curve: Curve.EaseInOut
    })
  }

  @Builder
  private buildTaskActionMenu() {
    Stack({ alignContent: Alignment.TopStart }) {
      Column() {}
        .width('100%')
        .height('100%')
        .backgroundColor('#01000000')
        .onClick(() => {
          this.actionMenuTaskId = 0;
          this.pressedActionMenuItem = '';
        })

      Column({ space: 2 }) {
        this.buildTaskActionMenuItem('pin', this.getActionMenuPinLabel(), false, () => {
            void this.toggleTaskPinned(this.actionMenuTaskId);
        })
        this.buildTaskActionMenuItem('trash', 'Delete', true, () => {
          this.beginMenuDelete();
        })
      }
      .width(TASK_ACTION_PANEL_WIDTH)
      .padding(8)
      .backgroundColor(SF_COLOR_CARD)
      .borderRadius(12)
      .shadow({
        radius: 12,
        color: '#16000000',
        offsetX: 0,
        offsetY: 6
      })
      .margin({
        top: TASK_ACTION_PANEL_TOP_OFFSET,
        left: SF_SPACE_PAGE
      })
    }
    .width('100%')
    .height('100%')
  }

  private getTaskRenderKey(task: StudyTask): string {
    return this.visibleTasksSignature + '|' +
      task.id.toString() + '|' +
      task.title + '|' +
      task.category + '|' +
      task.deadline + '|' +
      task.estimatedHours.toString() + '|' +
      task.importance.toString() + '|' +
      task.priority + '|' +
      task.status + '|' +
      task.notes + '|' +
      (task.pinned ? 'pinned' : 'unpinned') + '|' +
      (this.removingTaskId === task.id ? 'removing' : 'stable');
  }

  private getFilterSignature(): string {
    return this.buildFilterSignature(this.selectedCategory, this.searchText, this.statusFilter);
  }

  private buildFilterSignature(selectedCategory: string, searchText: string, statusFilter: string): string {
    return selectedCategory + '|' + searchText + '|' + statusFilter;
  }

  private openTaskDetail(taskId: number): void {
    router.pushUrl({
      url: 'pages/TaskDetailPage',
      params: {
        taskId: taskId,
        source: 'taskList'
      }
    });
  }

  private navigateToDashboard(): void {
    router.back();
  }

  @Builder
  private buildTaskItem(task: StudyTask) {
    TaskCard({
      title: task.title,
      category: task.category,
      deadline: task.deadline,
      priority: task.priority,
      notes: task.notes,
      pinned: task.pinned,
      completed: task.status === 'Completed',
      externalRemoving: this.removingTaskId === task.id,
      onOpen: () => {
        this.openTaskDetail(task.id);
      },
      onToggleStatus: () => {
        this.toggleTaskStatus(task.id);
      },
      onDelete: () => {
        void this.deleteTaskAfterExit(task.id);
      },
      onLongPress: () => {
        this.showStatusFilterMenu = false;
        this.actionMenuTaskId = task.id;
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
                compact: true,
                tone: 'filter',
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
                compact: true,
                tone: 'filter',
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
              Column({ space: 12 }) {
                ForEach(this.visibleTasks, (task: StudyTask) => {
                  this.buildTaskItem(task)
                }, (task: StudyTask) => this.getTaskRenderKey(task))
              }
              .width('100%')
              .opacity(this.listSettling ? 0.9 : 1)
              .key('task-list-' + this.visibleTasksSignature)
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
          leadingIcon: 'plus',
          onAction: () => {
            router.pushUrl({
              url: 'pages/AddTaskPage',
              params: {
                mode: 'add',
                source: 'taskList'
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

      if (this.actionMenuTaskId > 0) {
        this.buildTaskActionMenu()
      }
    }
    .width('100%')
    .height('100%')
    .padding(SF_SPACE_PAGE)
    .backgroundColor(SF_COLOR_BACKGROUND)
  }
}
