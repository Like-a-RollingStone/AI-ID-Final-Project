import {
  SF_COLOR_BORDER,
  SF_COLOR_CARD,
  SF_FONT_FAMILY_BODY,
  SF_COLOR_MUTED_TEXT,
  SF_FONT_TAG
} from '../theme/DesignTokens';
import { AppIcon } from './AppIcon';

const CATEGORY_BADGE_HEIGHT: number = 26;
const CATEGORY_BADGE_RADIUS: number = 8;

@Component
export struct CategoryBadge {
  @Prop label: string = '';

  build() {
    Row({ space: 6 }) {
      AppIcon({
        name: 'tag',
        iconSize: 14,
        tone: 'secondary'
      })

      Text(this.label)
        .fontSize(SF_FONT_TAG)
        .fontWeight(FontWeight.Medium)
        .fontFamily(SF_FONT_FAMILY_BODY)
        .fontColor(SF_COLOR_MUTED_TEXT)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
    }
    .height(CATEGORY_BADGE_HEIGHT)
    .padding({
      left: 10,
      right: 10
    })
    .backgroundColor(SF_COLOR_CARD)
    .borderRadius(CATEGORY_BADGE_RADIUS)
    .border({
      width: 1,
      color: SF_COLOR_BORDER
    })
    .alignItems(VerticalAlign.Center)
  }
}
