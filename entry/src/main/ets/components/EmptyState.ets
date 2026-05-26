import {
  SF_COLOR_SECONDARY_TEXT,
  SF_FONT_BODY,
  SF_FONT_FAMILY_BODY,
  SF_FONT_META,
  SF_FONT_META_SMALL
} from '../theme/DesignTokens';

@Component
export struct EmptyState {
  @Prop title: string = '';
  @Prop message: string = '';
  @Prop compact: boolean = false;

  private getContainerPadding(): number {
    return this.compact ? 20 : 24;
  }

  private getTitleFontSize(): number {
    return this.compact ? SF_FONT_META : SF_FONT_BODY;
  }

  private getMessageFontSize(): number {
    return this.compact ? SF_FONT_META_SMALL : SF_FONT_META;
  }

  private getVerticalPadding(): number {
    return this.compact ? 6 : 40;
  }

  build() {
    Column({ space: this.compact ? 6 : 8 }) {
      Text(this.title)
        .fontSize(this.getTitleFontSize())
        .fontWeight(FontWeight.Regular)
        .fontFamily(SF_FONT_FAMILY_BODY)
        .fontColor(SF_COLOR_SECONDARY_TEXT)
        .textAlign(TextAlign.Center)
        .width('100%')

      Text(this.message)
        .fontSize(this.getMessageFontSize())
        .fontFamily(SF_FONT_FAMILY_BODY)
        .fontColor(SF_COLOR_SECONDARY_TEXT)
        .textAlign(TextAlign.Center)
        .width('100%')
        .lineHeight(this.compact ? 18 : 20)
        .opacity(this.compact ? 0.8 : 0.88)
    }
    .width('100%')
    .padding({
      top: this.getVerticalPadding(),
      bottom: this.getVerticalPadding(),
      left: this.getContainerPadding(),
      right: this.getContainerPadding()
    })
  }
}
