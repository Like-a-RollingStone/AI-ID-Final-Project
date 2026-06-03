import { CategoryBadge } from './CategoryBadge';
import { AppIcon } from './AppIcon';
import { PriorityTag } from './PriorityTag';
import { formatTaskCardDeadlineText, getTaskCardUrgencyTone } from '../utils/DeadlineRules';
import {
  SF_COLOR_BORDER,
  SF_COLOR_CARD,
  SF_FONT_FAMILY_BODY,
  SF_COLOR_PRIMARY_ACTION,
  SF_COLOR_PRIMARY_FOREGROUND,
  SF_COLOR_PRIMARY_TEXT,
  SF_COLOR_SECONDARY_TEXT,
  SF_COLOR_TASK_CARD_COMPLETED_META_BG_END,
  SF_COLOR_TASK_CARD_COMPLETED_META_BG_START,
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
  SF_COLOR_TASK_CARD_CRITICAL_BORDER,
  SF_COLOR_TASK_CARD_CRITICAL_SHADOW,
  SF_COLOR_TASK_CARD_CRITICAL_SURFACE_END,
  SF_COLOR_TASK_CARD_CRITICAL_SURFACE_MID,
  SF_COLOR_TASK_CARD_CRITICAL_SURFACE_START,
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
  SF_COLOR_TASK_CARD_STATUS_RING,
  SF_COLOR_TASK_CARD_SURFACE_END,
  SF_COLOR_TASK_CARD_SURFACE_MID,
  SF_COLOR_TASK_CARD_SURFACE_START,
  SF_COLOR_TASK_CARD_UPCOMING_BORDER,
  SF_COLOR_TASK_CARD_UPCOMING_SHADOW,
  SF_COLOR_TASK_CARD_UPCOMING_SURFACE_END,
  SF_COLOR_TASK_CARD_UPCOMING_SURFACE_MID,
  SF_COLOR_TASK_CARD_UPCOMING_SURFACE_START,
  SF_RADIUS_BASE,
  SF_RADIUS_PILL,
  SF_FONT_META_SMALL,
  SF_FONT_TAG_SYSTEM
} from '../theme/DesignTokens';

const TASK_CARD_TITLE_SIZE: number = 17;
const TASK_CARD_DEADLINE_BADGE_WIDTH: number = 144;
const TASK_CARD_DEADLINE_BADGE_HEIGHT: number = 28;
const TASK_CARD_COLLAPSE_HEIGHT: number = 0;
const TASK_CARD_EXPANDED_MAX_HEIGHT: number = 188;
const TASK_CARD_SWIPE_LIMIT: number = -120;
const TASK_CARD_SWIPE_THRESHOLD: number = -96;
const OVERDUE_PULSE_INTERVAL_MS: number = 1400;
const TASK_CARD_STAMP_DURATION_MS: number = 180;
const TASK_CARD_CONFIRM_DELAY_MS: number = 400;
const TASK_CARD_EXIT_DURATION_MS: number = 420;

@Component
export struct TaskCard {
  @Prop title: string = '';
  @Prop category: string = '';
  @Watch('syncUrgencyVisual') @Prop deadline: string = '';
  @Prop priority: string = 'Low';
  @Prop notes: string = '';
  @Prop pinned: boolean = false;
  @Watch('syncCompletedVisual') @Prop completed: boolean = false;
  @Watch('syncExternalRemoving') @Prop externalRemoving: boolean = false;
  @State completedVisual: boolean = false;
  @State overduePulseActive: boolean = false;
  @State cardPressed: boolean = false;
  @State cardExiting: boolean = false;
  @State swipeOffsetX: number = 0;
  @State checkboxPressed: boolean = false;
  @State actionLocked: boolean = false;
  @State longPressHandled: boolean = false;
  private overduePulseTimer: number = -1;
  onOpen: () => void = () => {};
  onToggleStatus: () => void = () => {};
  onDelete: () => void = () => {};
  onLongPress: () => void = () => {};

  aboutToAppear(): void {
    this.completedVisual = this.completed;
    this.syncOverduePulseTimer(this.completed);
    if (this.externalRemoving) {
      this.syncExternalRemoving();
    }
  }

  aboutToDisappear(): void {
    this.stopOverduePulse();
  }

  private syncCompletedVisual(): void {
    animateTo({
      duration: 180,
      curve: Curve.EaseInOut
    }, () => {
      this.completedVisual = this.completed;
    });
    if (this.completed) {
      this.stopOverduePulse();
      return;
    }
    this.syncOverduePulseTimer(this.completed);
  }

  private syncUrgencyVisual(): void {
    this.syncOverduePulseTimer();
  }

  private syncExternalRemoving(): void {
    if (!this.externalRemoving || this.cardExiting) {
      return;
    }
    this.actionLocked = true;
    this.beginExitAnimation();
    setTimeout(() => {
      this.onDelete();
    }, TASK_CARD_EXIT_DURATION_MS);
  }

  private isCompleted(): boolean {
    return this.completedVisual;
  }

  private getTitleColor(): string {
    return this.isCompleted() ? SF_COLOR_SECONDARY_TEXT : SF_COLOR_PRIMARY_TEXT;
  }

  private getDescriptionColor(): string {
    return SF_COLOR_SECONDARY_TEXT;
  }

  private getNotesText(): string {
    const notes = this.notes.trim();
    if (notes.length > 0) {
      return notes;
    }
    return 'No notes added.';
  }

  private getDeadlineText(): string {
    return formatTaskCardDeadlineText(this.deadline);
  }

  private getStatusButtonBackground(): string {
    return this.isCompleted() ? SF_COLOR_PRIMARY_ACTION : SF_COLOR_CARD;
  }

  private getStatusButtonBorderColor(): string {
    return this.isCompleted() ? SF_COLOR_PRIMARY_ACTION : SF_COLOR_TASK_CARD_STATUS_RING;
  }

  private getUrgencyTone(completed: boolean = this.isCompleted()): string {
    return getTaskCardUrgencyTone(this.deadline, completed);
  }

  private isOverdueTone(completed: boolean = this.isCompleted()): boolean {
    return this.getUrgencyTone(completed) === 'overdue';
  }

  private syncOverduePulseTimer(completed: boolean = this.isCompleted()): void {
    if (this.isOverdueTone(completed)) {
      if (this.overduePulseTimer < 0) {
        this.overduePulseTimer = setInterval(() => {
          animateTo({
            duration: 700,
            curve: Curve.EaseInOut
          }, () => {
            this.overduePulseActive = !this.overduePulseActive;
          });
        }, OVERDUE_PULSE_INTERVAL_MS);
      }
      return;
    }

    this.stopOverduePulse();
  }

  private stopOverduePulse(): void {
    if (this.overduePulseTimer >= 0) {
      clearInterval(this.overduePulseTimer);
      this.overduePulseTimer = -1;
    }
    this.overduePulseActive = false;
  }

  private getOverduePulseBorderColor(): string {
    return this.overduePulseActive ? SF_COLOR_TASK_CARD_OVERDUE_BORDER_PULSE : SF_COLOR_TASK_CARD_OVERDUE_BORDER;
  }

  private getOverduePulseShadowColor(): string {
    return this.overduePulseActive ? SF_COLOR_TASK_CARD_OVERDUE_SHADOW_PULSE : SF_COLOR_TASK_CARD_OVERDUE_SHADOW;
  }

  private getCardGradient(): LinearGradientOptions {
    const tone = this.getUrgencyTone();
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

  private getCardBorderColor(): string {
    const tone = this.getUrgencyTone();
    if (tone === 'overdue') {
      return this.getOverduePulseBorderColor();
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

  private getCardBorderWidth(): number {
    const tone = this.getUrgencyTone();
    if (tone === 'overdue') {
      return 2;
    }
    if (tone === 'critical' || tone === 'soon') {
      return 2;
    }
    return 1;
  }

  private getCardShadowColor(): string {
    const tone = this.getUrgencyTone();
    if (tone === 'overdue') {
      return this.getOverduePulseShadowColor();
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

  private getCardShadowRadius(): number {
    return this.cardPressed ? 4 : 8;
  }

  private getCardShadowOffsetY(): number {
    return this.cardPressed ? 1 : 2;
  }

  private getCardOpacity(): number {
    if (this.cardExiting) {
      return 0;
    }
    const swipeDistance = Math.abs(this.swipeOffsetX);
    if (swipeDistance <= 0) {
      return 1;
    }
    return Math.max(0.78, 1 - swipeDistance / 480);
  }

  private getCardScale(): number {
    if (this.cardExiting) {
      return 0.95;
    }
    return this.cardPressed ? 0.988 : 1;
  }

  private getCardTranslateY(): number {
    return this.cardExiting ? 10 : 0;
  }

  private getCardMaxHeight(): number {
    return this.cardExiting ? TASK_CARD_COLLAPSE_HEIGHT : TASK_CARD_EXPANDED_MAX_HEIGHT;
  }

  private getCheckboxScale(): number {
    return this.checkboxPressed ? 0.8 : 1;
  }

  private getDeadlineTextColor(): string {
    const tone = this.getUrgencyTone();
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

  private getDeadlineGradient(): LinearGradientOptions {
    const tone = this.getUrgencyTone();
    if (tone === 'overdue') {
      return {
        angle: 90,
        colors: [
          [
            this.overduePulseActive ?
              SF_COLOR_TASK_CARD_DEADLINE_OVERDUE_PULSE_START :
              SF_COLOR_TASK_CARD_DEADLINE_OVERDUE_START,
            0
          ],
          [
            this.overduePulseActive ?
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

  private handleToggleStatus(): void {
    if (this.actionLocked) {
      return;
    }
    this.actionLocked = true;
    const nextCompleted = !this.completedVisual;
    animateTo({
      duration: TASK_CARD_STAMP_DURATION_MS,
      curve: Curve.EaseOut
    }, () => {
      this.checkboxPressed = true;
      this.completedVisual = nextCompleted;
    });
    setTimeout(() => {
      animateTo({
        duration: TASK_CARD_STAMP_DURATION_MS,
        curve: Curve.EaseOut
      }, () => {
        this.checkboxPressed = false;
      });
    }, TASK_CARD_STAMP_DURATION_MS);
    if (nextCompleted) {
      this.stopOverduePulse();
    } else {
      this.syncOverduePulseTimer(nextCompleted);
    }
    setTimeout(() => {
      this.beginExitAnimation();
      setTimeout(() => {
        this.onToggleStatus();
      }, TASK_CARD_EXIT_DURATION_MS);
    }, TASK_CARD_CONFIRM_DELAY_MS);
  }

  private beginExitAnimation(): void {
    animateTo({
      duration: TASK_CARD_EXIT_DURATION_MS,
      curve: Curve.EaseInOut
    }, () => {
      this.cardExiting = true;
      this.swipeOffsetX = 0;
    });
  }

  private handleSwipeUpdate(offsetX: number): void {
    if (this.actionLocked) {
      return;
    }
    this.cardPressed = false;
    const nextOffset = Math.max(TASK_CARD_SWIPE_LIMIT, Math.min(0, offsetX));
    this.swipeOffsetX = nextOffset;
  }

  private handleSwipeEnd(): void {
    if (this.actionLocked) {
      return;
    }
    if (this.swipeOffsetX <= TASK_CARD_SWIPE_THRESHOLD) {
      this.actionLocked = true;
      this.beginExitAnimation();
      setTimeout(() => {
        this.onDelete();
      }, TASK_CARD_EXIT_DURATION_MS);
      return;
    }
    animateTo({
      duration: 180,
      curve: Curve.EaseOut
    }, () => {
      this.swipeOffsetX = 0;
    });
  }

  build() {
    Column({ space: 10 }) {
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
          .scale({
            x: this.getCheckboxScale(),
            y: this.getCheckboxScale()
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
            Row({ space: 4 }) {
              if (this.pinned) {
                AppIcon({
                  name: 'pin',
                  iconSize: 16,
                  tone: 'secondary'
                })
              }

              Text(this.title)
                .fontSize(TASK_CARD_TITLE_SIZE)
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
            }
            .layoutWeight(1)
            .alignItems(VerticalAlign.Center)

            PriorityTag({
              priority: this.priority,
              context: 'taskCard'
            })
          }
          .width('100%')
          .alignItems(VerticalAlign.Top)

          Text(this.getNotesText())
            .width('100%')
            .fontSize(SF_FONT_META_SMALL)
            .fontFamily(SF_FONT_FAMILY_BODY)
            .fontColor(this.getDescriptionColor())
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
          if (!this.actionLocked && !this.longPressHandled) {
            this.onOpen();
          }
        })
        .onTouch((event: TouchEvent) => {
          if (this.actionLocked || Math.abs(this.swipeOffsetX) > 0) {
            return;
          }
          if (event.type === TouchType.Down) {
            animateTo({
              duration: 120,
              curve: Curve.EaseInOut
            }, () => {
              this.cardPressed = true;
            });
          } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
            animateTo({
              duration: 120,
              curve: Curve.EaseInOut
            }, () => {
              this.cardPressed = false;
            });
          }
        })
      }
      .width('100%')
      .alignItems(VerticalAlign.Top)

      Stack({ alignContent: Alignment.Center }) {
        Row() {
          CategoryBadge({
            label: this.category,
            context: 'taskCard'
          })
        }
        .width('100%')
        .justifyContent(FlexAlign.Start)
        .alignItems(VerticalAlign.Center)
        .padding({
          left: 36
        })

        Row() {
          Row() {
            Text(this.getDeadlineText())
              .width('100%')
              .fontSize(SF_FONT_TAG_SYSTEM)
              .fontWeight(FontWeight.Bold)
              .fontFamily(SF_FONT_FAMILY_BODY)
              .fontColor(this.getDeadlineTextColor())
              .textAlign(TextAlign.Start)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
            .width(TASK_CARD_DEADLINE_BADGE_WIDTH)
            .height(TASK_CARD_DEADLINE_BADGE_HEIGHT)
            .justifyContent(FlexAlign.Center)
            .alignItems(VerticalAlign.Center)
            .padding({
              left: 14,
              right: 14
            })
            .linearGradient(this.getDeadlineGradient())
            .borderRadius(SF_RADIUS_PILL)
        }
        .width('100%')
        .justifyContent(FlexAlign.End)
        .alignItems(VerticalAlign.Center)
      }
      .width('100%')
      .height(TASK_CARD_DEADLINE_BADGE_HEIGHT)
    }
    .width('100%')
    .padding({
      left: 18,
      right: 18,
      top: 18,
      bottom: 18
    })
    .constraintSize({
      maxHeight: this.getCardMaxHeight()
    })
    .clip(true)
    .linearGradient(this.getCardGradient())
    .borderRadius(SF_RADIUS_BASE)
    .border({
      width: this.getCardBorderWidth(),
      color: this.getCardBorderColor()
    })
    .shadow({
      radius: this.getCardShadowRadius(),
      color: this.getCardShadowColor(),
      offsetX: 0,
      offsetY: this.getCardShadowOffsetY()
    })
    .scale({
      x: this.getCardScale(),
      y: this.getCardScale()
    })
    .translate({
      x: this.swipeOffsetX,
      y: this.getCardTranslateY()
    })
    .opacity(this.getCardOpacity())
    .gesture(
      PanGesture({
        fingers: 1,
        direction: PanDirection.Horizontal,
        distance: 8
      })
        .onActionUpdate((event: GestureEvent) => {
          this.handleSwipeUpdate(event.offsetX);
        })
        .onActionEnd(() => {
          this.handleSwipeEnd();
        })
        .onActionCancel(() => {
          this.handleSwipeEnd();
        })
    )
    .parallelGesture(
      LongPressGesture({
        fingers: 1,
        repeat: false,
        duration: 550
      })
        .onAction(() => {
          if (!this.actionLocked) {
            animateTo({
              duration: 180,
              curve: Curve.EaseOut
            }, () => {
              this.cardPressed = false;
            });
            this.longPressHandled = true;
            this.onLongPress();
            setTimeout(() => {
              this.longPressHandled = false;
            }, 650);
          }
        })
    )
  }
}
