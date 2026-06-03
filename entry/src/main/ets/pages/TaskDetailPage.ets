import { common } from '@kit.AbilityKit';
import { router } from '@kit.ArkUI';
import { CategoryBadge } from '../components/CategoryBadge';
import { PrimaryButton } from '../components/PrimaryButton';
import { PriorityTag } from '../components/PriorityTag';
import { StandardTopBar } from '../components/StandardTopBar';
import { AppIcon } from '../components/AppIcon';
import { StudyTask } from '../models/StudyTask';
import { taskStore } from '../stores/TaskStore';
import { parseDeadlineString } from '../utils/DeadlineRules';
import { applySecondaryPageSystemBars } from '../utils/SystemBarColors';
import {
  SF_COLOR_BACKGROUND,
  SF_COLOR_BORDER,
  SF_COLOR_CARD,
  SF_FONT_FAMILY_BODY,
  SF_COLOR_MUTED_SURFACE,
  SF_COLOR_MUTED_TEXT,
  SF_COLOR_PRIMARY_ACTION,
  SF_COLOR_PRIMARY_TEXT,
  SF_COLOR_SECONDARY_TEXT,
  SF_FONT_BODY,
  SF_FONT_META,
  SF_RADIUS_BASE,
  SF_RADIUS_PILL,
  SF_SPACE_PAGE
} from '../theme/DesignTokens';

interface TaskDetailParams {
  taskId?: number | string;
  source?: string;
}

@Entry
@Component
struct TaskDetailPage {
  @State taskId: number = 0;
  @State sourcePage: string = '';
  @State hasTaskSnapshot: boolean = false;
  @State taskSnapshot: StudyTask = new StudyTask(0, '', '', '', 0, 0, 'Low', '', '', '');

  aboutToAppear(): void {
    applySecondaryPageSystemBars(this.getAbilityContext());
    void this.loadSelectedTask();
  }

  onPageShow(): void {
    applySecondaryPageSystemBars(this.getAbilityContext());
    void this.loadSelectedTask();
  }

  private getAbilityContext(): common.UIAbilityContext {
    return getContext(this) as common.UIAbilityContext;
  }

  private async loadSelectedTask(): Promise<void> {
    const params = router.getParams() as TaskDetailParams;
    this.updateSourcePage(params?.source);
    const taskIdFromParams = this.resolveTaskId(params?.taskId);
    const taskId = taskIdFromParams !== undefined ? taskIdFromParams : this.getCurrentTaskId();
    if (taskId === undefined) {
      this.taskId = 0;
      this.clearTaskSnapshot();
      return;
    }

    await taskStore.loadTasks(this.getAbilityContext());
    this.taskId = taskId;
    this.refreshTaskSnapshot();
  }

  private updateSourcePage(source: string | undefined): void {
    if (source !== undefined && source.length > 0) {
      this.sourcePage = source;
    }
  }

  private getCurrentTaskId(): number | undefined {
    return this.taskId > 0 ? this.taskId : undefined;
  }

  private resolveTaskId(value: number | string | undefined): number | undefined {
    if (typeof value === 'number') {
      return value > 0 ? value : undefined;
    }
    if (typeof value === 'string') {
      const parsed = Number(value);
      return parsed > 0 ? parsed : undefined;
    }
    return undefined;
  }

  private hasSelectedTask(): boolean {
    return this.hasTaskSnapshot;
  }

  private getSelectedTask(): StudyTask {
    return this.taskSnapshot;
  }

  private clearTaskSnapshot(): void {
    this.hasTaskSnapshot = false;
    this.taskSnapshot = new StudyTask(0, '', '', '', 0, 0, 'Low', '', '', '');
  }

  private cloneTask(task: StudyTask): StudyTask {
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

  private refreshTaskSnapshot(): void {
    const task = taskStore.getTaskById(this.taskId);
    if (task === undefined) {
      this.clearTaskSnapshot();
      return;
    }

    this.taskSnapshot = this.cloneTask(task);
    this.hasTaskSnapshot = true;
  }

  private isCompleted(): boolean {
    return this.hasTaskSnapshot && this.taskSnapshot.status === 'Completed';
  }

  private getNotesText(): string {
    const notes = this.getSelectedTask().notes.trim();
    if (notes.length > 0) {
      return notes;
    }
    return 'No additional notes.';
  }

  private getPrimaryTextColor(): string {
    return this.isCompleted() ? SF_COLOR_SECONDARY_TEXT : SF_COLOR_PRIMARY_TEXT;
  }

  private getBodyTextColor(): string {
    return this.isCompleted() ? SF_COLOR_SECONDARY_TEXT : SF_COLOR_SECONDARY_TEXT;
  }

  private getCategoryTextColor(): string {
    return this.isCompleted() ? SF_COLOR_SECONDARY_TEXT : SF_COLOR_MUTED_TEXT;
  }

  private getDeadlineDate(): Date | undefined {
    return parseDeadlineString(this.getSelectedTask().deadline);
  }

  private isOverdue(): boolean {
    const deadlineDate = this.getDeadlineDate();
    if (deadlineDate === undefined) {
      return false;
    }
    return deadlineDate.getTime() < Date.now();
  }

  private formatNumber(value: number): string {
    if (value < 10) {
      return '0' + value.toString();
    }
    return value.toString();
  }

  private formatDeadlineDate(date: Date): string {
    const monthNames: string[] = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    let hour = date.getHours();
    const suffix = hour >= 12 ? 'PM' : 'AM';
    hour = hour % 12;
    if (hour === 0) {
      hour = 12;
    }
    return monthNames[date.getMonth()] + ' ' +
      date.getDate().toString() + ', ' +
      date.getFullYear().toString() + ' at ' +
      hour.toString() + ':' +
      this.formatNumber(date.getMinutes()) + ' ' +
      suffix;
  }

  private getDeadlineText(): string {
    const rawDeadline = this.getSelectedTask().deadline.trim();
    if (rawDeadline.length === 0) {
      return 'No deadline set';
    }

    const deadlineDate = this.getDeadlineDate();
    if (deadlineDate === undefined) {
      return rawDeadline;
    }

    const prefix = this.isOverdue() ? 'Overdue: ' : 'Due: ';
    return prefix + this.formatDeadlineDate(deadlineDate);
  }

  private getDeadlineTextColor(): string {
    return this.isOverdue() ? '#D95C5C' : this.getBodyTextColor();
  }

  private getEstimatedHoursText(): string {
    const hours = this.getSelectedTask().estimatedHours;
    return 'Estimated time: ' + hours.toString() + (hours === 1 ? ' hour' : ' hours');
  }

  private async toggleTaskStatus(): Promise<void> {
    const task = await taskStore.toggleTaskStatus(this.taskId, this.getAbilityContext());
    if (task !== undefined) {
      this.taskSnapshot = this.cloneTask(task);
      this.hasTaskSnapshot = true;
    }
  }

  private async deleteTask(): Promise<void> {
    const deleted = await taskStore.deleteTask(this.taskId, this.getAbilityContext());
    if (deleted) {
      if (this.sourcePage === 'taskList') {
        router.back();
        return;
      }
      router.replaceUrl({ url: 'pages/TaskListPage' });
    }
  }

  private navigateBack(): void {
    router.back();
  }

  private openEditTask(): void {
    if (!this.hasSelectedTask()) {
      return;
    }
    router.pushUrl({
      url: 'pages/AddTaskPage',
      params: {
        mode: 'edit',
        taskId: this.taskId
      }
    });
  }

  build() {
    Column() {
      StandardTopBar({
        title: 'Task Details',
        rightIcon: this.hasSelectedTask() ? 'pencil' : '',
        rightVariant: 'outlined',
        onBack: () => {
          this.navigateBack();
        },
        onRightAction: () => {
          this.openEditTask();
        }
      })

      Scroll() {
        Column({ space: 24 }) {
          if (this.hasSelectedTask()) {
            Column({ space: 16 }) {
              Row({ space: 12 }) {
                Text(this.getSelectedTask().title)
                  .layoutWeight(1)
                  .fontSize(24)
                  .fontWeight(FontWeight.Medium)
                  .fontFamily(SF_FONT_FAMILY_BODY)
                  .fontColor(this.getPrimaryTextColor())
                  .maxLines(3)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
              }
              .width('100%')
              .alignItems(VerticalAlign.Top)

              Text(this.getNotesText())
                .width('100%')
                .fontSize(SF_FONT_BODY)
                .fontFamily(SF_FONT_FAMILY_BODY)
                .fontColor(this.getBodyTextColor())
                .textAlign(TextAlign.Start)
                .lineHeight(24)
                .maxLines(5)
                .textOverflow({ overflow: TextOverflow.Ellipsis })

              Row({ space: 8 }) {
                PriorityTag({ priority: this.getSelectedTask().priority })

                CategoryBadge({
                  label: this.getSelectedTask().category
                })
              }
              .width('100%')

              Row({ space: 8 }) {
                AppIcon({
                  name: 'calendar',
                  iconSize: 16,
                  tone: this.isOverdue() ? 'accent' : 'secondary'
                })

                Text(this.getDeadlineText())
                  .layoutWeight(1)
                  .fontSize(SF_FONT_META)
                  .fontWeight(this.isOverdue() ? FontWeight.Medium : FontWeight.Regular)
                  .fontFamily(SF_FONT_FAMILY_BODY)
                  .fontColor(this.getDeadlineTextColor())
                  .lineHeight(20)
                  .maxLines(2)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
              }
              .width('100%')
              .alignItems(VerticalAlign.Top)

              Row({ space: 8 }) {
                AppIcon({
                  name: 'clock',
                  iconSize: 16,
                  tone: 'secondary'
                })

                Text(this.getEstimatedHoursText())
                  .layoutWeight(1)
                  .fontSize(SF_FONT_META)
                  .fontFamily(SF_FONT_FAMILY_BODY)
                  .fontColor(this.getBodyTextColor())
              }
              .width('100%')
              .alignItems(VerticalAlign.Center)

              Column({ space: 12 }) {
                Row()
                  .width('100%')
                  .height(1)
                  .backgroundColor(SF_COLOR_BORDER)

                Row() {
                  Text('Status')
                    .fontSize(SF_FONT_META)
                    .fontFamily(SF_FONT_FAMILY_BODY)
                    .fontColor(SF_COLOR_SECONDARY_TEXT)
                    .layoutWeight(1)

                  Text(this.getSelectedTask().status)
                    .fontSize(SF_FONT_META)
                    .fontWeight(FontWeight.Medium)
                    .fontFamily(SF_FONT_FAMILY_BODY)
                    .fontColor(this.getPrimaryTextColor())
                }
                .width('100%')

                Row() {
                  Text('Importance')
                    .fontSize(SF_FONT_META)
                    .fontFamily(SF_FONT_FAMILY_BODY)
                    .fontColor(SF_COLOR_SECONDARY_TEXT)
                    .layoutWeight(1)

                  Text(this.getSelectedTask().importance.toString())
                    .fontSize(SF_FONT_META)
                    .fontWeight(FontWeight.Medium)
                    .fontFamily(SF_FONT_FAMILY_BODY)
                    .fontColor(this.getPrimaryTextColor())
                }
                .width('100%')

                Row() {
                  Text('Created At')
                    .fontSize(SF_FONT_META)
                    .fontFamily(SF_FONT_FAMILY_BODY)
                    .fontColor(SF_COLOR_SECONDARY_TEXT)
                    .layoutWeight(1)

                  Text(this.getSelectedTask().createdAt)
                    .fontSize(SF_FONT_META)
                    .fontWeight(FontWeight.Medium)
                    .fontFamily(SF_FONT_FAMILY_BODY)
                    .fontColor(this.getPrimaryTextColor())
                }
                .width('100%')
              }
              .width('100%')
            }
            .width('100%')
            .padding({
              left: 25,
              right: 25,
              top: 25,
              bottom: 24
            })
            .backgroundColor(SF_COLOR_CARD)
            .borderRadius(SF_RADIUS_BASE)
            .border({
              width: 1,
              color: SF_COLOR_BORDER
            })
            .shadow({
              radius: 8,
              color: '#12000000',
              offsetX: 0,
              offsetY: 2
            })
            .opacity(this.isCompleted() ? 0.62 : 1)
          } else {
            Text('Task not found.')
              .fontSize(SF_FONT_BODY)
              .fontFamily(SF_FONT_FAMILY_BODY)
              .fontColor(SF_COLOR_SECONDARY_TEXT)
          }
        }
        .width('100%')
        .padding({
          left: SF_SPACE_PAGE,
          right: SF_SPACE_PAGE,
          top: 24,
          bottom: this.hasSelectedTask() ? 120 : 32
        })
        .alignItems(HorizontalAlign.Start)
      }
      .layoutWeight(1)
      .width('100%')

      if (this.hasSelectedTask()) {
        Row({ space: 12 }) {
          PrimaryButton({
            label: this.isCompleted() ? 'Mark as Active' : 'Mark as Complete',
            onAction: () => {
              this.toggleTaskStatus();
            }
          })
            .layoutWeight(1)

          PrimaryButton({
            label: 'Delete',
            variant: 'secondary',
            onAction: () => {
              this.deleteTask();
            }
          })
            .width(108)
        }
        .width('100%')
        .height(97)
        .padding({
          left: SF_SPACE_PAGE,
          right: SF_SPACE_PAGE,
          top: 25,
          bottom: 24
        })
        .alignItems(VerticalAlign.Top)
        .backgroundColor(SF_COLOR_BACKGROUND)
        .border({
          width: {
            top: 1
          },
          color: SF_COLOR_BORDER
        })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(SF_COLOR_BACKGROUND)
  }
}
