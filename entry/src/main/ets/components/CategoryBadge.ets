import {
  SF_COLOR_BORDER,
  SF_COLOR_CARD,
  SF_FONT_FAMILY_BODY,
  SF_COLOR_MUTED_TEXT,
  SF_COLOR_SECONDARY_TEXT,
  SF_COLOR_TASK_CARD_CATEGORY_BADGE_BG,
  SF_FONT_TAG_SYSTEM
} from '../theme/DesignTokens';
import { AppIcon } from './AppIcon';

const CATEGORY_BADGE_HEIGHT: number = 26;
const CATEGORY_BADGE_RADIUS: number = 8;
const TASK_CARD_CATEGORY_BADGE_HEIGHT: number = 21;
const TASK_CARD_CATEGORY_BADGE_RADIUS: number = 4;

@Component
export struct CategoryBadge {
  @Prop label: string = '';
  @Prop context: string = 'default';

  private isTaskCardContext(): boolean {
    return this.context === 'taskCard';
  }

  private getBackgroundColor(): string {
    return this.isTaskCardContext() ? SF_COLOR_TASK_CARD_CATEGORY_BADGE_BG : SF_COLOR_CARD;
  }

  private getTextColor(): string {
    return this.isTaskCardContext() ? SF_COLOR_SECONDARY_TEXT : SF_COLOR_MUTED_TEXT;
  }

  private getBorderWidth(): number {
    return this.isTaskCardContext() ? 0 : 1;
  }

  private getHeight(): number {
    return this.isTaskCardContext() ? TASK_CARD_CATEGORY_BADGE_HEIGHT : CATEGORY_BADGE_HEIGHT;
  }

  private getRadius(): number {
    return this.isTaskCardContext() ? TASK_CARD_CATEGORY_BADGE_RADIUS : CATEGORY_BADGE_RADIUS;
  }

  private getHorizontalPadding(): number {
    return this.isTaskCardContext() ? 8 : 10;
  }

  private getIconSize(): number {
    return this.isTaskCardContext() ? 12 : 14;
  }

  build() {
    Row({ space: this.isTaskCardContext() ? 4 : 6 }) {
      AppIcon({
        name: 'tag',
        iconSize: this.getIconSize(),
        tone: 'secondary'
      })

      Text(this.label)
        .fontSize(SF_FONT_TAG_SYSTEM)
        .fontWeight(FontWeight.Medium)
        .fontFamily(SF_FONT_FAMILY_BODY)
        .fontColor(this.getTextColor())
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
    }
    .height(this.getHeight())
    .padding({
      left: this.getHorizontalPadding(),
      right: this.getHorizontalPadding()
    })
    .backgroundColor(this.getBackgroundColor())
    .borderRadius(this.getRadius())
    .border({
      width: this.getBorderWidth(),
      color: SF_COLOR_BORDER
    })
    .alignItems(VerticalAlign.Center)
  }
}
