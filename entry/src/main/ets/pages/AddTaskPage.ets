import { router } from '@kit.ArkUI';

@Entry
@Component
struct AddTaskPage {
  build() {
    Column({ space: 16 }) {
      Text('Add Task')
        .fontSize(26)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1F2937')

      Text('AddTaskPage')
        .fontSize(20)
        .fontWeight(FontWeight.Medium)
        .fontColor('#1F2937')

      Text('Placeholder add page. Form fields and save logic will be added later.')
        .fontSize(16)
        .fontColor('#6B7280')

      Button('Save Task')
        .width('100%')
        .height(48)
        .enabled(false)

      Row({ space: 12 }) {
        Button('Dashboard')
          .height(48)
          .layoutWeight(1)
          .onClick(() => {
            router.replaceUrl({ url: 'pages/DashboardPage' });
          })

        Button('Task List')
          .height(48)
          .layoutWeight(1)
          .onClick(() => {
            router.replaceUrl({ url: 'pages/TaskListPage' });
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
