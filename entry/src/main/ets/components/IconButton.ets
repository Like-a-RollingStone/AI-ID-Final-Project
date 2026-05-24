import {
  SF_COLOR_BORDER,
  SF_COLOR_CARD,
  SF_COLOR_MUTED_SURFACE,
  SF_RADIUS_PILL
} from '../theme/DesignTokens';
import { AppIcon } from './AppIcon';

@Component
export struct IconButton {
  @Prop icon: string = 'search';
  @Prop buttonSize: number = 44;
  @Prop iconSize: number = 20;
  @Prop tone: string = 'primary';
  @Prop variant: string = 'ghost';
  @Prop selected: boolean = false;
  onTap: () => void = () => {};

  private getBackgroundColor(): string {
    if (this.variant === 'surface') {
      return SF_COLOR_MUTED_SURFACE;
    }
    return SF_COLOR_CARD;
  }

  private getBorderWidth(): number {
    return this.variant === 'ghost' ? 0 : 1;
  }

  private getBorderColor(): string {
    if (this.selected) {
      return '#D27760';
    }
    return SF_COLOR_BORDER;
  }

  private getIconTone(): string {
    if (this.selected) {
      return 'accent';
    }
    return this.tone;
  }

  build() {
    Row() {
      AppIcon({
        name: this.icon,
        iconSize: this.iconSize,
        tone: this.getIconTone()
      })
    }
    .width(this.buttonSize)
    .height(this.buttonSize)
    .justifyContent(FlexAlign.Center)
    .alignItems(VerticalAlign.Center)
    .backgroundColor(this.getBackgroundColor())
    .borderRadius(SF_RADIUS_PILL)
    .border({
      width: this.getBorderWidth(),
      color: this.getBorderColor()
    })
    .onClick(() => {
      this.onTap();
    })
  }
}
