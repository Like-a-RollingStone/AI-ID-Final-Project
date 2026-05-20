import { router } from '@kit.ArkUI';
import { sampleTasks } from '../data/sampleTasks';
import { StudyTask } from '../models/StudyTask';

@Entry
@Component
struct TaskListPage {
  build() {
    Column({ space: 16 }) {
      Text('Task List')
        .fontSize(26)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1F2937')

      Text('TaskListPage')
        .fontSize(20)
        .fontWeight(FontWeight.Medium)
        .fontColor('#1F2937')

      Text('Sample tasks are stored in memory for this stage.')
        .fontSize(16)
        .fontColor('#6B7280')

      List({ space: 12 }) {
        ForEach(sampleTasks, (task: StudyTask) => {
          ListItem() {
            Column({ space: 8 }) {
              Row() {
                Text(task.title)
                  .fontSize(18)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#1F2937')
                  .layoutWeight(1)

                Text(task.priority)
                  .fontSize(14)
                  .fontColor('#5B6CFF')
              }
              .width('100%')

              Text(task.category)
                .fontSize(14)
                .fontColor('#6B7280')

              Row() {
                Text('Deadline: ' + task.deadline)
                  .fontSize(14)
                  .fontColor('#6B7280')
                  .layoutWeight(1)

                Text(task.status)
                  .fontSize(14)
                  .fontColor('#6B7280')
              }
              .width('100%')
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#FFFFFF')
            .borderRadius(12)
          }
          .onClick(() => {
            router.pushUrl({
              url: 'pages/TaskDetailPage',
              params: {
                taskId: task.id
              }
            });
          })
        }, (task: StudyTask) => task.id.toString())
      }
      .width('100%')
      .layoutWeight(1)

      Row({ space: 12 }) {
        Button('Back')
          .height(48)
          .layoutWeight(1)
          .onClick(() => {
            router.back();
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
