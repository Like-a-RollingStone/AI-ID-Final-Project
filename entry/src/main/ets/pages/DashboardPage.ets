import { common } from '@kit.AbilityKit';
import { router } from '@kit.ArkUI';
import { AppIcon } from '../components/AppIcon';
import { CategoryBadge } from '../components/CategoryBadge';
import { IconButton } from '../components/IconButton';
import { PriorityTag } from '../components/PriorityTag';
import { StudyTask } from '../models/StudyTask';
import { taskStore } from '../stores/TaskStore';
import { parseDeadlineString } from '../utils/DeadlineRules';
import {
  SF_COLOR_BACKGROUND,
  SF_COLOR_BORDER,
  SF_COLOR_CARD,
  SF_FONT_FAMILY_BODY,
  SF_FONT_FAMILY_DISPLAY,
  SF_COLOR_PRIMARY_ACTION,
  SF_COLOR_PRIMARY_TEXT,
  SF_COLOR_SECONDARY_TEXT,
  SF_FONT_BODY,
  SF_FONT_FAMILY_DISPLAY_ITALIC,
  SF_FONT_FAMILY_DISPLAY_STRONG,
  SF_FONT_META,
  SF_RADIUS_BASE,
  SF_RADIUS_PILL,
  SF_SPACE_PAGE
} from '../theme/DesignTokens';

const DASHBOARD_SUBTITLE: string = 'Take a breath. Every great journey is but a series of small steps.';

@Entry
@Component
struct DashboardPage {
  @State allTasks: StudyTask[] = [];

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
    this.allTasks = taskStore.getTasks().map((task: StudyTask) => this.createTaskSnapshot(task));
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

  private getNow(): Date {
    return new Date();
  }

  private getDateLabel(): string {
    const now = this.getNow();
    const weekdays: string[] = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];
    const months: string[] = ['January', 'February', 'March', 'April', 'May', 'June', 'July',
      'August', 'September', 'October', 'November', 'December'];
    return weekdays[now.getDay()] + ', ' + months[now.getMonth()] + ' ' + this.getOrdinalDate(now.getDate());
  }

  private getOrdinalDate(day: number): string {
    const remainder100 = day % 100;
    if (remainder100 >= 11 && remainder100 <= 13) {
      return day.toString() + 'th';
    }

    const remainder10 = day % 10;
    if (remainder10 === 1) {
      return day.toString() + 'st';
    }
    if (remainder10 === 2) {
      return day.toString() + 'nd';
    }
    if (remainder10 === 3) {
      return day.toString() + 'rd';
    }
    return day.toString() + 'th';
  }

  private getGreetingText(): string {
    const hour = this.getNow().getHours();
    if (hour < 6) {
      return 'The quiet hours of night.';
    }
    if (hour < 12) {
      return 'Dawn whispers of new possibilities.';
    }
    if (hour < 17) {
      return 'The afternoon unfolds its quiet rhythm.';
    }
    if (hour < 21) {
      return 'Dusk brings a gentle close to the day.';
    }
    return 'The night embraces your reflections.';
  }

  private getRemainingCount(): number {
    let count = 0;
    this.allTasks.forEach((task: StudyTask) => {
      if (task.status !== 'Completed') {
        count += 1;
      }
    });
    return count;
  }

  private getCompletedCount(): number {
    let count = 0;
    this.allTasks.forEach((task: StudyTask) => {
      if (task.status === 'Completed') {
        count += 1;
      }
    });
    return count;
  }

  private getSuggestedFocusTask(): StudyTask | undefined {
    const activeTasks = this.allTasks.filter((task: StudyTask) => task.status !== 'Completed');
    if (activeTasks.length === 0) {
      return undefined;
    }

    const sortedTasks = activeTasks.slice();
    sortedTasks.sort((left: StudyTask, right: StudyTask) => this.compareSuggestedFocus(left, right));
    return sortedTasks[0];
  }

  private hasSuggestedFocusTask(): boolean {
    return this.getSuggestedFocusTask() !== undefined;
  }

  private compareSuggestedFocus(left: StudyTask, right: StudyTask): number {
    const overdueCompare = this.toOverdueRank(right) - this.toOverdueRank(left);
    if (overdueCompare !== 0) {
      return overdueCompare;
    }

    const priorityCompare = this.toPriorityRank(right.priority) - this.toPriorityRank(left.priority);
    if (priorityCompare !== 0) {
      return priorityCompare;
    }

    const deadlineCompare = this.compareDeadlinePriority(left.deadline, right.deadline);
    if (deadlineCompare !== 0) {
      return deadlineCompare;
    }

    const importanceCompare = right.importance - left.importance;
    if (importanceCompare !== 0) {
      return importanceCompare;
    }

    return this.compareCreatedAt(left.createdAt, right.createdAt);
  }

  private toOverdueRank(task: StudyTask): number {
    return this.isTaskOverdue(task) ? 1 : 0;
  }

  private toPriorityRank(priority: string): number {
    if (priority === 'High') {
      return 3;
    }
    if (priority === 'Medium') {
      return 2;
    }
    return 1;
  }

  private compareDeadlinePriority(leftDeadline: string, rightDeadline: string): number {
    const leftDate = parseDeadlineString(leftDeadline);
    const rightDate = parseDeadlineString(rightDeadline);
    if (leftDate === undefined && rightDate === undefined) {
      return 0;
    }
    if (leftDate === undefined) {
      return 1;
    }
    if (rightDate === undefined) {
      return -1;
    }
    return leftDate.getTime() - rightDate.getTime();
  }

  private compareCreatedAt(leftCreatedAt: string, rightCreatedAt: string): number {
    const leftDate = this.parseSimpleDate(leftCreatedAt);
    const rightDate = this.parseSimpleDate(rightCreatedAt);
    if (leftDate === undefined && rightDate === undefined) {
      return 0;
    }
    if (leftDate === undefined) {
      return 1;
    }
    if (rightDate === undefined) {
      return -1;
    }
    return leftDate.getTime() - rightDate.getTime();
  }

  private parseSimpleDate(value: string): Date | undefined {
    const trimmed = value.trim();
    if (trimmed.length === 0) {
      return undefined;
    }
    const parts = trimmed.split('-');
    if (parts.length !== 3) {
      return undefined;
    }
    const year = Number(parts[0]);
    const month = Number(parts[1]);
    const day = Number(parts[2]);
    if ([year, month, day].some((item: number) => item !== item)) {
      return undefined;
    }
    return new Date(year, month - 1, day, 0, 0, 0, 0);
  }

  private isTaskOverdue(task: StudyTask): boolean {
    const deadlineDate = parseDeadlineString(task.deadline);
    if (deadlineDate === undefined) {
      return false;
    }
    return deadlineDate.getTime() < Date.now();
  }

  private getSuggestedDescription(): string {
    const task = this.getSuggestedFocusTask();
    if (task === undefined) {
      return 'All caught up for now.';
    }

    const notes = task.notes.trim();
    if (notes.length > 0) {
      return notes;
    }
    return 'No additional notes.';
  }

  private getSuggestedTitle(): string {
    const task = this.getSuggestedFocusTask();
    if (task === undefined) {
      return 'All caught up for now.';
    }
    return task.title;
  }

  private getSuggestedPriority(): string {
    const task = this.getSuggestedFocusTask();
    if (task === undefined) {
      return 'Low';
    }
    return task.priority;
  }

  private getSuggestedCategory(): string {
    const task = this.getSuggestedFocusTask();
    if (task === undefined) {
      return 'Focus';
    }
    return task.category;
  }

  private getSuggestedDeadlineText(): string {
    const task = this.getSuggestedFocusTask();
    if (task === undefined) {
      return 'No active tasks';
    }

    const deadlineDate = parseDeadlineString(task.deadline);
    if (deadlineDate === undefined) {
      return 'No deadline';
    }

    if (this.isTaskOverdue(task)) {
      return 'Overdue';
    }
    return 'Due ' + this.formatShortDate(deadlineDate);
  }

  private formatShortDate(date: Date): string {
    const months: string[] = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[date.getMonth()] + ' ' + date.getDate().toString();
  }

  private getSuggestedMetaText(): string {
    const task = this.getSuggestedFocusTask();
    if (task === undefined) {
      return 'Create a task or visit your list to keep the day moving.';
    }
    const hours = task.estimatedHours;
    return hours.toString() + (hours === 1 ? ' hour estimated' : ' hours estimated');
  }

  private getSuggestedDeadlineTextColor(): string {
    const task = this.getSuggestedFocusTask();
    if (task === undefined) {
      return SF_COLOR_SECONDARY_TEXT;
    }
    return this.isTaskOverdue(task) ? SF_COLOR_PRIMARY_ACTION : SF_COLOR_SECONDARY_TEXT;
  }

  private getSuggestedCardBorderColor(): string {
    const task = this.getSuggestedFocusTask();
    if (task !== undefined && this.isTaskOverdue(task)) {
      return '#F5B1A2';
    }
    return SF_COLOR_BORDER;
  }

  private openSuggestedTask(): void {
    const task = this.getSuggestedFocusTask();
    if (task === undefined) {
      return;
    }
    router.pushUrl({
      url: 'pages/TaskDetailPage',
      params: {
        taskId: task.id
      }
    });
  }

  private openTaskList(): void {
    router.pushUrl({ url: 'pages/TaskListPage' });
  }

  private openAddTask(): void {
    router.pushUrl({
      url: 'pages/AddTaskPage',
      params: {
        mode: 'add'
      }
    });
  }

  @Builder
  private buildHeader() {
    Row() {
      Row({ space: 8 }) {
        AppIcon({
          name: 'leaf',
          iconSize: 16,
          tone: 'secondary'
        })

        Text(this.getDateLabel())
          .fontSize(SF_FONT_META)
          .fontFamily(SF_FONT_FAMILY_BODY)
          .fontColor(SF_COLOR_SECONDARY_TEXT)
      }
      .alignItems(VerticalAlign.Center)

      IconButton({
        icon: 'plus',
        iconSize: 20,
        variant: 'outlined',
        onTap: () => {
        this.openAddTask();
        }
      })
    }
    .width('100%')
    .justifyContent(FlexAlign.SpaceBetween)
    .alignItems(VerticalAlign.Center)
  }

  @Builder
  private buildHero() {
    Column({ space: 6 }) {
      Text(this.getGreetingText())
        .fontSize(30)
        .fontFamily(SF_FONT_FAMILY_DISPLAY)
        .fontColor(SF_COLOR_PRIMARY_TEXT)
        .maxLines(3)
        .lineHeight(34)

      Text(DASHBOARD_SUBTITLE)
        .fontSize(14)
        .fontFamily(SF_FONT_FAMILY_DISPLAY_ITALIC)
        .fontColor(SF_COLOR_SECONDARY_TEXT)
        .lineHeight(20)
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  private buildStatCard(label: string, value: number) {
    Column({ space: 8 }) {
      Text(label)
        .fontSize(SF_FONT_META)
        .fontFamily(SF_FONT_FAMILY_BODY)
        .fontColor(SF_COLOR_SECONDARY_TEXT)

      Text(value.toString())
        .fontSize(28)
        .fontFamily(SF_FONT_FAMILY_DISPLAY_STRONG)
        .fontColor(SF_COLOR_PRIMARY_TEXT)
    }
    .width('100%')
    .padding(12)
    .backgroundColor(SF_COLOR_CARD)
    .borderRadius(SF_RADIUS_BASE)
    .border({
      width: 1,
      color: SF_COLOR_BORDER
    })
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  private buildSuggestedSection() {
    Column({ space: 8 }) {
      Row() {
        Text('Suggested Focus')
          .fontSize(20)
          .fontFamily(SF_FONT_FAMILY_DISPLAY)
          .fontColor(SF_COLOR_PRIMARY_TEXT)

        Text('Suggested')
          .fontSize(12)
          .fontWeight(FontWeight.Medium)
          .fontFamily(SF_FONT_FAMILY_BODY)
          .fontColor(SF_COLOR_PRIMARY_ACTION)
          .padding({
            left: 10,
            right: 10,
            top: 5,
            bottom: 5
          })
          .backgroundColor('#FCE7E1')
          .borderRadius(SF_RADIUS_PILL)
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)

      if (this.hasSuggestedFocusTask()) {
        Column({ space: 8 }) {
          Text(this.getSuggestedTitle())
            .fontSize(20)
            .fontWeight(FontWeight.Medium)
            .fontFamily(SF_FONT_FAMILY_BODY)
            .fontColor(SF_COLOR_PRIMARY_TEXT)
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })

          Text(this.getSuggestedDescription())
            .width('100%')
            .fontSize(15)
            .fontFamily(SF_FONT_FAMILY_BODY)
            .fontColor(SF_COLOR_SECONDARY_TEXT)
            .textAlign(TextAlign.Start)
            .maxLines(2)
            .lineHeight(20)
            .textOverflow({ overflow: TextOverflow.Ellipsis })

          Row({ space: 8 }) {
            PriorityTag({
              priority: this.getSuggestedPriority(),
              displayStyle: 'card'
            })

            CategoryBadge({
              label: this.getSuggestedCategory()
            })
          }
          .width('100%')
          .alignItems(VerticalAlign.Center)

          Text(this.getSuggestedDeadlineText())
            .fontSize(SF_FONT_META)
            .fontWeight(FontWeight.Medium)
            .fontFamily(SF_FONT_FAMILY_BODY)
            .fontColor(this.getSuggestedDeadlineTextColor())

          Text(this.getSuggestedMetaText())
            .fontSize(SF_FONT_META)
            .fontFamily(SF_FONT_FAMILY_BODY)
            .fontColor(SF_COLOR_SECONDARY_TEXT)
        }
        .width('100%')
        .padding(12)
        .backgroundColor(SF_COLOR_CARD)
        .borderRadius(SF_RADIUS_BASE)
        .border({
          width: 1,
          color: this.getSuggestedCardBorderColor()
        })
        .alignItems(HorizontalAlign.Start)
        .onClick(() => {
          this.openSuggestedTask();
        })
      } else {
        Column({ space: 8 }) {
          Text('All caught up for now.')
            .fontSize(SF_FONT_BODY)
            .fontWeight(FontWeight.Medium)
            .fontFamily(SF_FONT_FAMILY_BODY)
            .fontColor(SF_COLOR_SECONDARY_TEXT)

          Text(this.getSuggestedMetaText())
            .fontSize(SF_FONT_META)
            .fontFamily(SF_FONT_FAMILY_BODY)
            .fontColor(SF_COLOR_SECONDARY_TEXT)
            .opacity(0.88)
        }
        .width('100%')
        .padding(12)
        .backgroundColor(SF_COLOR_CARD)
        .borderRadius(SF_RADIUS_BASE)
        .border({
          width: 1,
          color: SF_COLOR_BORDER
        })
        .alignItems(HorizontalAlign.Start)
      }
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  private buildViewAllCard() {
    Row({ space: 16 }) {
      Column({ space: 8 }) {
        Text('View All Tasks')
          .fontSize(20)
          .fontFamily(SF_FONT_FAMILY_DISPLAY)
          .fontColor(SF_COLOR_PRIMARY_TEXT)

        Text('See your full timeline and backlog')
          .fontSize(SF_FONT_META)
          .fontFamily(SF_FONT_FAMILY_BODY)
          .fontColor(SF_COLOR_SECONDARY_TEXT)
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      IconButton({
        icon: 'arrow-right',
        iconSize: 20,
        variant: 'outlined',
        onTap: () => {
          this.openTaskList();
        }
      })
    }
    .width('100%')
    .padding(12)
    .backgroundColor(SF_COLOR_CARD)
    .borderRadius(SF_RADIUS_BASE)
    .border({
      width: 1,
      color: SF_COLOR_BORDER
    })
    .alignItems(VerticalAlign.Center)
    .onClick(() => {
      this.openTaskList();
    })
  }

  build() {
    Scroll() {
      Column({ space: 16 }) {
        Column({ space: 10 }) {
          this.buildHeader()
          this.buildHero()
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        Row({ space: 16 }) {
          Column() {
            this.buildStatCard('Remaining', this.getRemainingCount())
          }
          .layoutWeight(1)

          Column() {
            this.buildStatCard('Completed', this.getCompletedCount())
          }
          .layoutWeight(1)
        }
        .width('100%')
        .alignItems(VerticalAlign.Top)

        this.buildSuggestedSection()
        this.buildViewAllCard()
      }
      .width('100%')
      .padding({
        left: SF_SPACE_PAGE,
        right: SF_SPACE_PAGE,
        top: 8,
        bottom: 20
      })
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(SF_COLOR_BACKGROUND)
  }
}
