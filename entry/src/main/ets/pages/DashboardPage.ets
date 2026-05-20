import { router } from '@kit.ArkUI';

@Entry
@Component
struct DashboardPage {
  build() {
    Column({ space: 16 }) {
      Text('StudyFlow')
        .fontSize(28)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1F2937')

      Text('DashboardPage')
        .fontSize(20)
        .fontWeight(FontWeight.Medium)
        .fontColor('#1F2937')

      Text('Initial app skeleton. Task summary data will be added later.')
        .fontSize(16)
        .fontColor('#6B7280')

      Row({ space: 12 }) {
        Button('Task List')
          .height(48)
          .layoutWeight(1)
          .onClick(() => {
            router.pushUrl({ url: 'pages/TaskListPage' });
          })

        Button('Add Task')
          .height(48)
          .layoutWeight(1)
          .onClick(() => {
            router.pushUrl({ url: 'pages/AddTaskPage' });
          })
      }
        .width('100%')
    }
    .width('100%')
    .height('100%')
    .padding(24)
    .alignItems(HorizontalAlign.Start)
    .backgroundColor('#F7F8FA')
  }
}
