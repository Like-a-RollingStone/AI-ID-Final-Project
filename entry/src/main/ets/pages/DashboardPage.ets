import { common } from '@kit.AbilityKit';
import { router } from '@kit.ArkUI';
import { AppIcon } from '../components/AppIcon';
import { CategoryBadge } from '../components/CategoryBadge';
import { IconButton } from '../components/IconButton';
import { PriorityTag } from '../components/PriorityTag';
import { StudyTask } from '../models/StudyTask';
import { taskStore } from '../stores/TaskStore';
import { getTaskCardUrgencyTone, parseDeadlineString } from '../utils/DeadlineRules';
import { applyWarmSystemBars } from '../utils/SystemBarColors';
import {
  SF_COLOR_BACKGROUND,
  SF_COLOR_BORDER,
  SF_COLOR_CARD_PRESSED,
  SF_COLOR_CARD,
  SF_COLOR_TASK_CARD_COMPLETED_META_BG_END,
  SF_COLOR_TASK_CARD_COMPLETED_META_BG_START,
  SF_COLOR_TASK_CARD_CRITICAL_BORDER,
  SF_COLOR_TASK_CARD_CRITICAL_SHADOW,
  SF_COLOR_TASK_CARD_CRITICAL_SURFACE_END,
  SF_COLOR_TASK_CARD_CRITICAL_SURFACE_MID,
  SF_COLOR_TASK_CARD_CRITICAL_SURFACE_START,
  SF_COLOR_TASK_CARD_DEADLINE_ACCENT_TEXT,
  SF_COLOR_TASK_CARD_DEADLINE_NEUTRAL_END,
  SF_COLOR_TASK_CARD_DEADLINE_NEUTRAL_START,
  SF_COLOR_TASK_CARD_DEADLINE_NEUTRAL_TEXT,
  SF_COLOR_TASK_CARD_DEADLINE_OVERDUE_END,
  SF_COLOR_TASK_CARD_DEADLINE_OVERDUE_PULSE_END,
  SF_COLOR_TASK_CARD_DEADLINE_OVERDUE_PULSE_START,
  SF_COLOR_TASK_CARD_DEADLINE_OVERDUE_START,
  SF_COLOR_TASK_CARD_DEADLINE_SOFT_END,
  SF_COLOR_TASK_CARD_DEADLINE_SOFT_START,
  SF_COLOR_TASK_CARD_DEADLINE_SOFT_TEXT,
  SF_COLOR_TASK_CARD_DEADLINE_SOON_END,
  SF_COLOR_TASK_CARD_DEADLINE_SOON_START,
  SF_COLOR_TASK_CARD_DEADLINE_SOON_TEXT,
  SF_COLOR_TASK_CARD_DEADLINE_UPCOMING_END,
  SF_COLOR_TASK_CARD_DEADLINE_UPCOMING_START,
  SF_COLOR_TASK_CARD_OVERDUE_BORDER,
  SF_COLOR_TASK_CARD_OVERDUE_BORDER_PULSE,
  SF_COLOR_TASK_CARD_OVERDUE_SHADOW,
  SF_COLOR_TASK_CARD_OVERDUE_SHADOW_PULSE,
  SF_COLOR_TASK_CARD_OVERDUE_SURFACE_END,
  SF_COLOR_TASK_CARD_OVERDUE_SURFACE_MID,
  SF_COLOR_TASK_CARD_OVERDUE_SURFACE_START,
  SF_COLOR_TASK_CARD_SHADOW,
  SF_COLOR_TASK_CARD_SOON_BORDER,
  SF_COLOR_TASK_CARD_SOON_SHADOW,
  SF_COLOR_TASK_CARD_SOON_SURFACE_END,
  SF_COLOR_TASK_CARD_SOON_SURFACE_MID,
  SF_COLOR_TASK_CARD_SOON_SURFACE_START,
  SF_COLOR_TASK_CARD_SURFACE_END,
  SF_COLOR_TASK_CARD_SURFACE_MID,
  SF_COLOR_TASK_CARD_SURFACE_START,
  SF_COLOR_TASK_CARD_UPCOMING_BORDER,
  SF_COLOR_TASK_CARD_UPCOMING_SHADOW,
  SF_COLOR_TASK_CARD_UPCOMING_SURFACE_END,
  SF_COLOR_TASK_CARD_UPCOMING_SURFACE_MID,
  SF_COLOR_TASK_CARD_UPCOMING_SURFACE_START,
  SF_FONT_FAMILY_BODY,
  SF_FONT_FAMILY_DISPLAY,
  SF_COLOR_MUTED_SURFACE,
  SF_COLOR_PRIMARY_ACTION,
  SF_COLOR_PRIMARY_FOREGROUND,
  SF_COLOR_PRIMARY_TEXT,
  SF_COLOR_SECONDARY_TEXT,
  SF_FONT_BODY,
  SF_FONT_FAMILY_DISPLAY_ITALIC,
  SF_FONT_FAMILY_DISPLAY_STRONG,
  SF_FONT_META,
  SF_FONT_META_SMALL,
  SF_FONT_TAG_SYSTEM,
  SF_RADIUS_BASE,
  SF_RADIUS_PILL,
  SF_SPACE_PAGE
} from '../theme/DesignTokens';

const DASHBOARD_SUBTITLE: string = 'Take a breath. Every great journey is but a series of small steps.';
const DAY_IN_MS: number = 24 * 60 * 60 * 1000;
const SUGGESTED_CARD_HEIGHT: number = 184;
const SUGGESTED_OVERDUE_PULSE_INTERVAL_MS: number = 1400;

@Entry
@Component
struct DashboardPage {
  @State allTasks: StudyTask[] = [];
  @State suggestedOverduePulseActive: boolean = false;
  @State suggestedCardPressed: boolean = false;
  @State suggestedCompleting: boolean = false;
  @State suggestedExiting: boolean = false;
  @State suggestedEntering: boolean = false;
  @State suggestedActionLocked: boolean = false;
  @State viewAllPressed: boolean = false;
  private suggestedOverduePulseTimer: number = -1;

  aboutToAppear(): void {
    applyWarmSystemBars(this.getAbilityContext());
    void this.loadAndRefreshTasks();
  }

  aboutToDisappear(): void {
    this.stopSuggestedOverduePulse();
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
    this.allTasks = taskStore.getTasks().map((task: StudyTask) => this.createTaskSnapshot(task));
    this.syncSuggestedOverduePulseTimer();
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

  private getStatIconName(label: string): string {
    return label === 'Completed' ? 'circle-check' : 'clock';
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

  private getStartOfDay(date: Date): Date {
    return new Date(date.getFullYear(), date.getMonth(), date.getDate(), 0, 0, 0, 0);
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
      const overdueDays = Math.max(1, Math.ceil((Date.now() - deadlineDate.getTime()) / DAY_IN_MS));
      return 'Overdue by ' + overdueDays.toString() + 'd';
    }

    const todayStart = this.getStartOfDay(this.getNow());
    const deadlineStart = this.getStartOfDay(deadlineDate);
    const dayDiff = Math.round((deadlineStart.getTime() - todayStart.getTime()) / DAY_IN_MS);
    if (dayDiff <= 0) {
      return 'Due today';
    }
    if (dayDiff === 1) {
      return 'Due tomorrow';
    }
    return 'Due in ' + dayDiff.toString() + 'd';
  }

  private getSuggestedMetaText(): string {
    const task = this.getSuggestedFocusTask();
    if (task === undefined) {
      return 'Create a task or visit your list to keep the day moving.';
    }
    const hours = task.estimatedHours;
    return hours.toString() + (hours === 1 ? ' hour estimated' : ' hours estimated');
  }

  private getSuggestedEstimatedTagText(): string {
    const task = this.getSuggestedFocusTask();
    if (task === undefined) {
      return 'Estimated';
    }
    return 'Estimated ' + task.estimatedHours.toString() + 'h';
  }

  private getSuggestedDeadlineTextColor(): string {
    const tone = this.getSuggestedUrgencyTone();
    if (tone === 'standard') {
      return SF_COLOR_TASK_CARD_DEADLINE_NEUTRAL_TEXT;
    }
    if (tone === 'completed') {
      return SF_COLOR_SECONDARY_TEXT;
    }
    if (tone === 'upcoming') {
      return SF_COLOR_TASK_CARD_DEADLINE_SOFT_TEXT;
    }
    if (tone === 'soon') {
      return SF_COLOR_TASK_CARD_DEADLINE_SOON_TEXT;
    }
    return SF_COLOR_TASK_CARD_DEADLINE_ACCENT_TEXT;
  }

  private getSuggestedUrgencyTone(): string {
    const task = this.getSuggestedFocusTask();
    if (task === undefined) {
      return 'standard';
    }
    return getTaskCardUrgencyTone(task.deadline, task.status === 'Completed');
  }

  private isSuggestedOverdueTone(): boolean {
    return this.getSuggestedUrgencyTone() === 'overdue';
  }

  private syncSuggestedOverduePulseTimer(): void {
    if (this.isSuggestedOverdueTone()) {
      if (this.suggestedOverduePulseTimer < 0) {
        this.suggestedOverduePulseTimer = setInterval(() => {
          animateTo({
            duration: 700,
            curve: Curve.EaseInOut
          }, () => {
            this.suggestedOverduePulseActive = !this.suggestedOverduePulseActive;
          });
        }, SUGGESTED_OVERDUE_PULSE_INTERVAL_MS);
      }
      return;
    }

    this.stopSuggestedOverduePulse();
  }

  private stopSuggestedOverduePulse(): void {
    if (this.suggestedOverduePulseTimer >= 0) {
      clearInterval(this.suggestedOverduePulseTimer);
      this.suggestedOverduePulseTimer = -1;
    }
    this.suggestedOverduePulseActive = false;
  }

  private getSuggestedOverduePulseBorderColor(): string {
    return this.suggestedOverduePulseActive ?
      SF_COLOR_TASK_CARD_OVERDUE_BORDER_PULSE :
      SF_COLOR_TASK_CARD_OVERDUE_BORDER;
  }

  private getSuggestedOverduePulseShadowColor(): string {
    return this.suggestedOverduePulseActive ?
      SF_COLOR_TASK_CARD_OVERDUE_SHADOW_PULSE :
      SF_COLOR_TASK_CARD_OVERDUE_SHADOW;
  }

  private getSuggestedCardGradient(): LinearGradientOptions {
    const tone = this.getSuggestedUrgencyTone();
    if (tone === 'overdue') {
      return {
        angle: 152,
        colors: [
          [SF_COLOR_TASK_CARD_OVERDUE_SURFACE_START, 0],
          [SF_COLOR_TASK_CARD_OVERDUE_SURFACE_MID, 0.5],
          [SF_COLOR_TASK_CARD_OVERDUE_SURFACE_END, 1]
        ]
      };
    }
    if (tone === 'critical') {
      return {
        angle: 151,
        colors: [
          [SF_COLOR_TASK_CARD_CRITICAL_SURFACE_START, 0],
          [SF_COLOR_TASK_CARD_CRITICAL_SURFACE_MID, 0.5],
          [SF_COLOR_TASK_CARD_CRITICAL_SURFACE_END, 1]
        ]
      };
    }
    if (tone === 'soon') {
      return {
        angle: 151,
        colors: [
          [SF_COLOR_TASK_CARD_SOON_SURFACE_START, 0],
          [SF_COLOR_TASK_CARD_SOON_SURFACE_MID, 0.5],
          [SF_COLOR_TASK_CARD_SOON_SURFACE_END, 1]
        ]
      };
    }
    if (tone === 'upcoming') {
      return {
        angle: 151,
        colors: [
          [SF_COLOR_TASK_CARD_UPCOMING_SURFACE_START, 0],
          [SF_COLOR_TASK_CARD_UPCOMING_SURFACE_MID, 0.5],
          [SF_COLOR_TASK_CARD_UPCOMING_SURFACE_END, 1]
        ]
      };
    }
    return {
      angle: 151,
      colors: [
        [SF_COLOR_TASK_CARD_SURFACE_START, 0],
        [SF_COLOR_TASK_CARD_SURFACE_MID, 0.5],
        [SF_COLOR_TASK_CARD_SURFACE_END, 1]
      ]
    };
  }

  private getSuggestedCardBorderColor(): string {
    const tone = this.getSuggestedUrgencyTone();
    if (tone === 'overdue') {
      return this.getSuggestedOverduePulseBorderColor();
    }
    if (tone === 'critical') {
      return SF_COLOR_TASK_CARD_CRITICAL_BORDER;
    }
    if (tone === 'soon') {
      return SF_COLOR_TASK_CARD_SOON_BORDER;
    }
    if (tone === 'upcoming') {
      return SF_COLOR_TASK_CARD_UPCOMING_BORDER;
    }
    return SF_COLOR_BORDER;
  }

  private getSuggestedCardBorderWidth(): number {
    const tone = this.getSuggestedUrgencyTone();
    if (tone === 'overdue' || tone === 'critical' || tone === 'soon') {
      return 2;
    }
    return 1;
  }

  private getSuggestedCardShadowColor(): string {
    const tone = this.getSuggestedUrgencyTone();
    if (tone === 'overdue') {
      return this.getSuggestedOverduePulseShadowColor();
    }
    if (tone === 'critical') {
      return SF_COLOR_TASK_CARD_CRITICAL_SHADOW;
    }
    if (tone === 'soon') {
      return SF_COLOR_TASK_CARD_SOON_SHADOW;
    }
    if (tone === 'upcoming') {
      return SF_COLOR_TASK_CARD_UPCOMING_SHADOW;
    }
    return SF_COLOR_TASK_CARD_SHADOW;
  }

  private getSuggestedCardShadowRadius(): number {
    return this.suggestedCardPressed ? 4 : 8;
  }

  private getSuggestedCardShadowOffsetY(): number {
    return this.suggestedCardPressed ? 1 : 2;
  }

  private getSuggestedCardOpacity(): number {
    return this.suggestedExiting || this.suggestedEntering ? 0 : 1;
  }

  private getSuggestedCardTranslateY(): number {
    if (this.suggestedExiting) {
      return 10;
    }
    if (this.suggestedEntering) {
      return 15;
    }
    return 0;
  }

  private getSuggestedCardScale(): number {
    if (this.suggestedExiting || this.suggestedEntering) {
      return 0.95;
    }
    return this.suggestedCardPressed ? 0.988 : 1;
  }

  private getSuggestedDeadlineGradient(): LinearGradientOptions {
    const tone = this.getSuggestedUrgencyTone();
    if (tone === 'overdue') {
      return {
        angle: 90,
        colors: [
          [
            this.suggestedOverduePulseActive ?
              SF_COLOR_TASK_CARD_DEADLINE_OVERDUE_PULSE_START :
              SF_COLOR_TASK_CARD_DEADLINE_OVERDUE_START,
            0
          ],
          [
            this.suggestedOverduePulseActive ?
              SF_COLOR_TASK_CARD_DEADLINE_OVERDUE_PULSE_END :
              SF_COLOR_TASK_CARD_DEADLINE_OVERDUE_END,
            1
          ]
        ]
      };
    }
    if (tone === 'critical') {
      return {
        angle: 90,
        colors: [
          [SF_COLOR_TASK_CARD_DEADLINE_UPCOMING_START, 0],
          [SF_COLOR_TASK_CARD_DEADLINE_UPCOMING_END, 1]
        ]
      };
    }
    if (tone === 'soon') {
      return {
        angle: 90,
        colors: [
          [SF_COLOR_TASK_CARD_DEADLINE_SOON_START, 0],
          [SF_COLOR_TASK_CARD_DEADLINE_SOON_END, 1]
        ]
      };
    }
    if (tone === 'upcoming') {
      return {
        angle: 90,
        colors: [
          [SF_COLOR_TASK_CARD_DEADLINE_SOFT_START, 0],
          [SF_COLOR_TASK_CARD_DEADLINE_SOFT_END, 1]
        ]
      };
    }
    if (tone === 'completed') {
      return {
        angle: 90,
        colors: [
          [SF_COLOR_TASK_CARD_COMPLETED_META_BG_START, 0],
          [SF_COLOR_TASK_CARD_COMPLETED_META_BG_END, 1]
        ]
      };
    }
    return {
      angle: 90,
      colors: [
        [SF_COLOR_TASK_CARD_DEADLINE_NEUTRAL_START, 0],
        [SF_COLOR_TASK_CARD_DEADLINE_NEUTRAL_END, 1]
      ]
    };
  }

  private async toggleSuggestedTaskStatus(): Promise<void> {
    if (this.suggestedActionLocked) {
      return;
    }
    const task = this.getSuggestedFocusTask();
    if (task === undefined) {
      return;
    }
    this.suggestedActionLocked = true;
    animateTo({
      duration: 180,
      curve: Curve.EaseOut
    }, () => {
      this.suggestedCompleting = true;
    });

    setTimeout(() => {
      animateTo({
        duration: 300,
        curve: Curve.EaseInOut
      }, () => {
        this.suggestedExiting = true;
      });
    }, 400);

    setTimeout(() => {
      void this.completeSuggestedTaskAfterExit(task.id);
    }, 700);
  }

  private async completeSuggestedTaskAfterExit(taskId: number): Promise<void> {
    const updatedTask = await taskStore.toggleTaskStatus(taskId, this.getAbilityContext());
    if (updatedTask !== undefined) {
      await this.loadAndRefreshTasks();
    }
    this.suggestedCompleting = false;
    this.suggestedExiting = false;
    this.suggestedEntering = true;
    setTimeout(() => {
      animateTo({
        duration: 420,
        curve: Curve.EaseOut
      }, () => {
        this.suggestedEntering = false;
        this.suggestedActionLocked = false;
      });
    }, 30);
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
      Row({ space: 6 }) {
        AppIcon({
          name: this.getStatIconName(label),
          iconSize: 14,
          tone: 'secondary'
        })

        Text(label)
          .fontSize(SF_FONT_META)
          .fontFamily(SF_FONT_FAMILY_BODY)
          .fontColor(SF_COLOR_SECONDARY_TEXT)
      }
      .alignItems(VerticalAlign.Center)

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
      }
      .width('100%')
      .justifyContent(FlexAlign.Start)
      .alignItems(VerticalAlign.Center)

      if (this.hasSuggestedFocusTask()) {
        Row({ space: 12 }) {
          this.buildSuggestedStatusButton()

          Column({ space: 8 }) {
            Column({ space: 4 }) {
              Text(this.getSuggestedTitle())
                .width('100%')
                .fontSize(17)
                .fontWeight(FontWeight.Medium)
                .fontFamily(SF_FONT_FAMILY_BODY)
                .fontColor(SF_COLOR_PRIMARY_TEXT)
                .textAlign(TextAlign.Start)
                .maxLines(2)
                .textOverflow({ overflow: TextOverflow.Ellipsis })

              Stack({ alignContent: Alignment.TopStart }) {
                Text(this.getSuggestedDescription())
                  .width('100%')
                  .fontSize(12)
                  .fontFamily(SF_FONT_FAMILY_BODY)
                  .fontColor(SF_COLOR_SECONDARY_TEXT)
                  .textAlign(TextAlign.Start)
                  .maxLines(4)
                  .lineHeight(17)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
              }
              .width('100%')
              .height(68)
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)

            Row({ space: 8 }) {
              PriorityTag({
                priority: this.getSuggestedPriority(),
                context: 'taskCard'
              })

              CategoryBadge({
                label: this.getSuggestedCategory(),
                context: 'taskCard'
              })
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)

            Row({ space: 8 }) {
              this.buildSuggestedDeadlineBadge(this.getSuggestedDeadlineText())
              this.buildSuggestedMetaBadge(this.getSuggestedEstimatedTagText(), SF_COLOR_SECONDARY_TEXT)
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)
          }
          .layoutWeight(1)
          .height('100%')
          .alignItems(HorizontalAlign.Start)
          .justifyContent(FlexAlign.SpaceBetween)
          .onClick(() => {
            if (!this.suggestedActionLocked) {
              this.openSuggestedTask();
            }
          })
          .onTouch((event: TouchEvent) => {
            if (this.suggestedActionLocked) {
              return;
            }
            if (event.type === TouchType.Down) {
              animateTo({
                duration: 120,
                curve: Curve.EaseInOut
              }, () => {
                this.suggestedCardPressed = true;
              });
            } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
              animateTo({
                duration: 120,
                curve: Curve.EaseInOut
              }, () => {
                this.suggestedCardPressed = false;
              });
            }
          })
        }
        .alignItems(VerticalAlign.Top)
        .width('100%')
        .height(SUGGESTED_CARD_HEIGHT)
        .padding(14)
        .linearGradient(this.getSuggestedCardGradient())
        .borderRadius(SF_RADIUS_BASE)
        .border({
          width: this.getSuggestedCardBorderWidth(),
          color: this.getSuggestedCardBorderColor()
        })
        .shadow({
          radius: this.getSuggestedCardShadowRadius(),
          color: this.getSuggestedCardShadowColor(),
          offsetX: 0,
          offsetY: this.getSuggestedCardShadowOffsetY()
        })
        .scale({
          x: this.getSuggestedCardScale(),
          y: this.getSuggestedCardScale()
        })
        .translate({
          y: this.getSuggestedCardTranslateY()
        })
        .opacity(this.getSuggestedCardOpacity())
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
        .height(SUGGESTED_CARD_HEIGHT)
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
  private buildSuggestedStatusButton() {
    Text(this.suggestedCompleting ? '✓' : '')
      .width(24)
      .height(24)
      .fontSize(14)
      .fontWeight(FontWeight.Bold)
      .fontColor(SF_COLOR_PRIMARY_FOREGROUND)
      .textAlign(TextAlign.Center)
      .backgroundColor(this.suggestedCompleting ? SF_COLOR_PRIMARY_ACTION : SF_COLOR_CARD)
      .borderRadius(12)
      .border({
        width: 2,
        color: this.suggestedCompleting ? SF_COLOR_PRIMARY_ACTION : SF_COLOR_PRIMARY_ACTION
      })
      .scale({
        x: this.suggestedCompleting ? 0.92 : 1,
        y: this.suggestedCompleting ? 0.92 : 1
      })
      .animation({
        duration: 180,
        curve: Curve.EaseOut
      })
      .onClick(() => {
        this.toggleSuggestedTaskStatus();
      })
  }

  @Builder
  private buildSuggestedDeadlineBadge(label: string) {
    Text(label)
      .height(24)
      .fontSize(SF_FONT_TAG_SYSTEM)
      .fontWeight(FontWeight.Medium)
      .fontFamily(SF_FONT_FAMILY_BODY)
      .fontColor(this.getSuggestedDeadlineTextColor())
      .padding({
        left: 10,
        right: 10
      })
      .linearGradient(this.getSuggestedDeadlineGradient())
      .borderRadius(SF_RADIUS_PILL)
      .maxLines(1)
      .textOverflow({ overflow: TextOverflow.Ellipsis })
  }

  @Builder
  private buildSuggestedMetaBadge(label: string, color: string) {
    Text(label)
      .height(24)
      .fontSize(SF_FONT_TAG_SYSTEM)
      .fontWeight(FontWeight.Medium)
      .fontFamily(SF_FONT_FAMILY_BODY)
      .fontColor(color)
      .padding({
        left: 10,
        right: 10
      })
      .backgroundColor(SF_COLOR_MUTED_SURFACE)
      .borderRadius(SF_RADIUS_PILL)
      .maxLines(1)
      .textOverflow({ overflow: TextOverflow.Ellipsis })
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
          .fontSize(SF_FONT_META_SMALL)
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
    .backgroundColor(this.viewAllPressed ? SF_COLOR_CARD_PRESSED : SF_COLOR_CARD)
    .borderRadius(SF_RADIUS_BASE)
    .border({
      width: 1,
      color: SF_COLOR_BORDER
    })
    .alignItems(VerticalAlign.Center)
    .onClick(() => {
      this.openTaskList();
    })
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        this.viewAllPressed = true;
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        this.viewAllPressed = false;
      }
    })
    .animation({
      duration: 120,
      curve: Curve.EaseInOut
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
