import {
  SF_COLOR_BORDER,
  SF_COLOR_CARD,
  SF_FONT_FAMILY_DISPLAY,
  SF_COLOR_PRIMARY_TEXT,
  SF_SPACE_PAGE
} from '../theme/DesignTokens';
import { BackIconButton } from './BackIconButton';
import { IconButton } from './IconButton';

const STANDARD_TOP_BAR_HEIGHT: number = 58;

@Component
export struct StandardTopBar {
  @Prop title: string = '';
  @Prop rightIcon: string = '';
  @Prop rightVariant: string = 'surface';
  onBack: () => void = () => {};
  onRightAction: () => void = () => {};

  private hasRightAction(): boolean {
    return this.rightIcon.trim().length > 0;
  }

  build() {
    Row({ space: 12 }) {
      BackIconButton({
        onTap: () => {
          this.onBack();
        }
      })

      Text(this.title)
        .layoutWeight(1)
        .fontSize(20)
        .fontFamily(SF_FONT_FAMILY_DISPLAY)
        .fontColor(SF_COLOR_PRIMARY_TEXT)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })

      if (this.hasRightAction()) {
        IconButton({
          icon: this.rightIcon,
          iconSize: 20,
          variant: this.rightVariant,
          onTap: () => {
            this.onRightAction();
          }
        })
      }
    }
    .width('100%')
    .height(STANDARD_TOP_BAR_HEIGHT)
    .padding({
      left: SF_SPACE_PAGE - 10,
      right: SF_SPACE_PAGE,
      top: 7,
      bottom: 7
    })
    .alignItems(VerticalAlign.Center)
    .backgroundColor(SF_COLOR_CARD)
    .border({
      width: {
        bottom: 1
      },
      color: SF_COLOR_BORDER
    })
  }
}
