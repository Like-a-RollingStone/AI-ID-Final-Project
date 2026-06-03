@Component
export struct AppIcon {
  @Prop name: string = 'search';
  @Prop iconSize: number = 20;
  @Prop tone: string = 'primary';

  private isSecondaryTone(): boolean {
    return this.tone === 'secondary';
  }

  private isAccentTone(): boolean {
    return this.tone === 'accent';
  }

  private isInverseTone(): boolean {
    return this.tone === 'inverse';
  }

  build() {
    if (this.name === 'arrow-left') {
      if (this.isAccentTone()) {
        Image($r('app.media.icon_arrow_left_accent'))
          .width(this.iconSize)
          .height(this.iconSize)
      } else if (this.isSecondaryTone()) {
        Image($r('app.media.icon_arrow_left_secondary'))
          .width(this.iconSize)
          .height(this.iconSize)
      } else {
        Image($r('app.media.icon_arrow_left_primary'))
          .width(this.iconSize)
          .height(this.iconSize)
      }
    } else if (this.name === 'arrow-right') {
      if (this.isAccentTone()) {
        Image($r('app.media.icon_arrow_right_accent'))
          .width(this.iconSize)
          .height(this.iconSize)
      } else if (this.isSecondaryTone()) {
        Image($r('app.media.icon_arrow_right_secondary'))
          .width(this.iconSize)
          .height(this.iconSize)
      } else {
        Image($r('app.media.icon_arrow_right_primary'))
          .width(this.iconSize)
          .height(this.iconSize)
      }
    } else if (this.name === 'calendar') {
      if (this.isAccentTone()) {
        Image($r('app.media.icon_calendar_accent'))
          .width(this.iconSize)
          .height(this.iconSize)
      } else if (this.isSecondaryTone()) {
        Image($r('app.media.icon_calendar_secondary'))
          .width(this.iconSize)
          .height(this.iconSize)
      } else {
        Image($r('app.media.icon_calendar_primary'))
          .width(this.iconSize)
          .height(this.iconSize)
      }
    } else if (this.name === 'clock') {
      if (this.isAccentTone()) {
        Image($r('app.media.icon_clock_accent'))
          .width(this.iconSize)
          .height(this.iconSize)
      } else if (this.isSecondaryTone()) {
        Image($r('app.media.icon_clock_secondary'))
          .width(this.iconSize)
          .height(this.iconSize)
      } else {
        Image($r('app.media.icon_clock_primary'))
          .width(this.iconSize)
          .height(this.iconSize)
      }
    } else if (this.name === 'circle-check') {
      if (this.isAccentTone()) {
        Image($r('app.media.icon_circle_check_accent'))
          .width(this.iconSize)
          .height(this.iconSize)
      } else if (this.isSecondaryTone()) {
        Image($r('app.media.icon_circle_check_secondary'))
          .width(this.iconSize)
          .height(this.iconSize)
      } else {
        Image($r('app.media.icon_circle_check_primary'))
          .width(this.iconSize)
          .height(this.iconSize)
      }
    } else if (this.name === 'filter') {
      if (this.isAccentTone()) {
        Image($r('app.media.icon_filter_accent'))
          .width(this.iconSize)
          .height(this.iconSize)
      } else if (this.isSecondaryTone()) {
        Image($r('app.media.icon_filter_secondary'))
          .width(this.iconSize)
          .height(this.iconSize)
      } else {
        Image($r('app.media.icon_filter_primary'))
          .width(this.iconSize)
          .height(this.iconSize)
      }
    } else if (this.name === 'leaf') {
      if (this.isAccentTone()) {
        Image($r('app.media.icon_leaf_accent'))
          .width(this.iconSize)
          .height(this.iconSize)
      } else if (this.isSecondaryTone()) {
        Image($r('app.media.icon_leaf_secondary'))
          .width(this.iconSize)
          .height(this.iconSize)
      } else {
        Image($r('app.media.icon_leaf_primary'))
          .width(this.iconSize)
          .height(this.iconSize)
      }
    } else if (this.name === 'pencil') {
      if (this.isAccentTone()) {
        Image($r('app.media.icon_pencil_accent'))
          .width(this.iconSize)
          .height(this.iconSize)
      } else if (this.isSecondaryTone()) {
        Image($r('app.media.icon_pencil_secondary'))
          .width(this.iconSize)
          .height(this.iconSize)
      } else {
        Image($r('app.media.icon_pencil_primary'))
          .width(this.iconSize)
          .height(this.iconSize)
      }
    } else if (this.name === 'plus') {
      if (this.isInverseTone()) {
        Image($r('app.media.icon_plus_inverse'))
          .width(this.iconSize)
          .height(this.iconSize)
      } else if (this.isAccentTone()) {
        Image($r('app.media.icon_plus_accent'))
          .width(this.iconSize)
          .height(this.iconSize)
      } else if (this.isSecondaryTone()) {
        Image($r('app.media.icon_plus_secondary'))
          .width(this.iconSize)
          .height(this.iconSize)
      } else {
        Image($r('app.media.icon_plus_primary'))
          .width(this.iconSize)
          .height(this.iconSize)
      }
    } else if (this.name === 'pin') {
      if (this.isAccentTone()) {
        Image($r('app.media.icon_pin_accent'))
          .width(this.iconSize)
          .height(this.iconSize)
      } else if (this.isSecondaryTone()) {
        Image($r('app.media.icon_pin_secondary'))
          .width(this.iconSize)
          .height(this.iconSize)
      } else {
        Image($r('app.media.icon_pin_primary'))
          .width(this.iconSize)
          .height(this.iconSize)
      }
    } else if (this.name === 'tag') {
      if (this.isAccentTone()) {
        Image($r('app.media.icon_tag_accent'))
          .width(this.iconSize)
          .height(this.iconSize)
      } else if (this.isSecondaryTone()) {
        Image($r('app.media.icon_tag_secondary'))
          .width(this.iconSize)
          .height(this.iconSize)
      } else {
        Image($r('app.media.icon_tag_primary'))
          .width(this.iconSize)
          .height(this.iconSize)
      }
    } else if (this.name === 'trash') {
      if (this.isAccentTone()) {
        Image($r('app.media.icon_trash_accent'))
          .width(this.iconSize)
          .height(this.iconSize)
      } else if (this.isSecondaryTone()) {
        Image($r('app.media.icon_trash_secondary'))
          .width(this.iconSize)
          .height(this.iconSize)
      } else {
        Image($r('app.media.icon_trash_primary'))
          .width(this.iconSize)
          .height(this.iconSize)
      }
    } else {
      if (this.isAccentTone()) {
        Image($r('app.media.icon_search_accent'))
          .width(this.iconSize)
          .height(this.iconSize)
      } else if (this.isSecondaryTone()) {
        Image($r('app.media.icon_search_secondary'))
          .width(this.iconSize)
          .height(this.iconSize)
      } else {
        Image($r('app.media.icon_search_primary'))
          .width(this.iconSize)
          .height(this.iconSize)
      }
    }
  }
}
