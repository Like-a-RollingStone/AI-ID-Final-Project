import { IconButton } from './IconButton';

@Component
export struct BackIconButton {
  onTap: () => void = () => {};

  build() {
    IconButton({
      icon: 'arrow-left',
      iconSize: 22,
      variant: 'ghost',
      onTap: () => {
        this.onTap();
      }
    })
  }
}
