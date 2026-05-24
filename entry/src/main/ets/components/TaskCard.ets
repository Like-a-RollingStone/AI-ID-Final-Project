import { CategoryBadge } from './CategoryBadge';
import { PriorityTag } from './PriorityTag';
import { StudyTask } from '../models/StudyTask';
import {
  SF_COLOR_BORDER,
  SF_COLOR_CARD,
  SF_FONT_FAMILY_BODY,
  SF_COLOR_MUTED_SURFACE,
  SF_COLOR_MUTED_TEXT,
  SF_COLOR_PRIMARY_ACTION,
  SF_COLOR_PRIMARY_FOREGROUND,
  SF_COLOR_PRIMARY_TEXT,
  SF_COLOR_SECONDARY_TEXT,
  SF_FONT_META,
  SF_FONT_SECTION_TITLE,
  SF_FONT_TAG,
  SF_RADIUS_BASE,
  SF_RADIUS_PILL,
  SF_SPACE_CARD
} from '../theme/DesignTokens';

@Component
export struct TaskCard {
  @Prop task: StudyTask = new StudyTask(0, '', '', '', 0, 0, 'Low', 'Active', '', '');
  @Watch('syncCompletedVisual') @Prop completed: boolean = false;
  @State completedVisual: boolean = false;
  onOpen: () => void = () => {};
  onToggleStatus: () => void = () => {};
  onDelete: () => void = () => {};

  aboutToAppear(): void {
    this.completedVisual = this.completed;
  }

  private syncCompletedVisual(): void {
    animateTo({
      duration: 180,
      curve: Curve.EaseInOut
    }, () => {
      this.completedVisual = this.completed;
    });
  }

  private isCompleted(): boolean {
    return this.completedVisual;
  }

  private getTitleColor(): string {
    return this.isCompleted() ? SF_COLOR_SECONDARY_TEXT : SF_COLOR_PRIMARY_TEXT;
  }

  private getMetaColor(): string {
    return this.isCompleted() ? SF_COLOR_SECONDARY_TEXT : SF_COLOR_MUTED_TEXT;
  }

  private getNotesText(): string {
    const notes = this.task.notes.trim();
    if (notes.length > 0) {
      return notes;
    }
    return 'No notes added.';
  }

  private getDeadlineText(): string {
    const deadline = this.task.deadline.trim();
    if (deadline.length > 0) {
      return 'Due ' + this.getDisplayDeadline(deadline);
    }
    return 'No deadline';
  }

  private getDisplayDeadline(deadline: string): string {
    if (deadline.includes(' ')) {
      return deadline;
    }
    return deadline + ' 23:59';
  }

  private getStatusButtonBackground(): string {
    return this.isCompleted() ? SF_COLOR_PRIMARY_ACTION : SF_COLOR_CARD;
  }

  private getStatusButtonBorderColor(): string {
    return this.isCompleted() ? SF_COLOR_PRIMARY_ACTION : SF_COLOR_BORDER;
  }

  private handleToggleStatus(): void {
    const nextCompleted = !this.completedVisual;
    animateTo({
      duration: 180,
      curve: Curve.EaseInOut
    }, () => {
      this.completedVisual = nextCompleted;
    });
    this.onToggleStatus();
  }

  build() {
    Column({ space: 12 }) {
      Row({ space: 12 }) {
        Text(this.isCompleted() ? '✓' : '')
          .width(24)
          .height(24)
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor(SF_COLOR_PRIMARY_FOREGROUND)
          .textAlign(TextAlign.Center)
          .backgroundColor(this.getStatusButtonBackground())
          .borderRadius(12)
          .border({
            width: 2,
            color: this.getStatusButtonBorderColor()
          })
          .animation({
            duration: 180,
            curve: Curve.EaseInOut
          })
          .onClick(() => {
            this.handleToggleStatus();
          })

        Column({ space: 6 }) {
          Row({ space: 8 }) {
            Text(this.task.title)
              .fontSize(SF_FONT_SECTION_TITLE)
              .fontWeight(FontWeight.Medium)
              .fontFamily(SF_FONT_FAMILY_BODY)
              .fontColor(this.getTitleColor())
              .decoration({
                type: this.isCompleted() ? TextDecorationType.LineThrough : TextDecorationType.None,
                color: this.getTitleColor()
              })
              .maxLines(2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .layoutWeight(1)
              .animation({
                duration: 180,
                curve: Curve.EaseInOut
              })

            PriorityTag({
              priority: this.task.priority,
              displayStyle: 'card'
            })
          }
          .width('100%')

          Text(this.getNotesText())
            .width('100%')
            .fontSize(SF_FONT_META)
            .fontFamily(SF_FONT_FAMILY_BODY)
            .fontColor(this.getMetaColor())
            .textAlign(TextAlign.Start)
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .animation({
              duration: 180,
              curve: Curve.EaseInOut
            })
        }
        .layoutWeight(1)
        .onClick(() => {
          this.onOpen();
        })

        Text('Delete')
          .fontSize(SF_FONT_TAG)
          .fontWeight(FontWeight.Medium)
          .fontFamily(SF_FONT_FAMILY_BODY)
          .fontColor(SF_COLOR_PRIMARY_ACTION)
          .padding({
            left: 8,
            right: 8,
            top: 4,
            bottom: 4
          })
          .backgroundColor(SF_COLOR_MUTED_SURFACE)
          .borderRadius(SF_RADIUS_PILL)
          .onClick(() => {
            this.onDelete();
          })
      }
      .width('100%')
      .alignItems(VerticalAlign.Top)

      Row({ space: 8 }) {
        CategoryBadge({
          label: this.task.category
        })

        Text(this.getDeadlineText())
          .fontSize(SF_FONT_TAG)
          .fontWeight(FontWeight.Medium)
          .fontFamily(SF_FONT_FAMILY_BODY)
          .fontColor(SF_COLOR_SECONDARY_TEXT)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .padding({
            left: 12,
            right: 12,
            top: 5,
            bottom: 5
          })
          .backgroundColor(SF_COLOR_CARD)
          .border({
            width: 1,
            color: SF_COLOR_BORDER
          })
          .borderRadius(SF_RADIUS_PILL)
          .layoutWeight(1)
      }
      .width('100%')
      .padding({
        left: 36
      })
    }
    .width('100%')
    .padding(SF_SPACE_CARD)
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
    .animation({
      duration: 180,
      curve: Curve.EaseInOut
    })
    .opacity(this.isCompleted() ? 0.62 : 1)
  }
}
