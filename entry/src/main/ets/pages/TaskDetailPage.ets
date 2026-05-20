import { router } from '@kit.ArkUI';
import { sampleTasks } from '../data/sampleTasks';
import { StudyTask } from '../models/StudyTask';

interface TaskDetailParams {
  taskId?: number;
}

@Entry
@Component
struct TaskDetailPage {
  @State taskId: number = 0;
  @State taskIndex: number = -1;

  aboutToAppear(): void {
    const params = router.getParams() as TaskDetailParams;
    if (params !== undefined && params.taskId !== undefined) {
      this.taskId = params.taskId;
      this.taskIndex = this.findTaskIndex(params.taskId);
    }
  }

  private findTaskIndex(taskId: number): number {
    return sampleTasks.findIndex((task: StudyTask) => task.id === taskId);
  }

  private hasSelectedTask(): boolean {
    return this.taskIndex >= 0;
  }

  private getSelectedTask(): StudyTask {
    if (this.taskIndex >= 0) {
      return sampleTasks[this.taskIndex];
    }
    return sampleTasks[0];
  }

  build() {
    Column({ space: 16 }) {
      Text('Task Detail')
        .fontSize(26)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1F2937')

      Text('TaskDetailPage')
        .fontSize(20)
        .fontWeight(FontWeight.Medium)
        .fontColor('#1F2937')

      if (this.hasSelectedTask()) {
        Column({ space: 12 }) {
          Text(this.getSelectedTask().title)
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1F2937')

          Row() {
            Text('Category')
              .fontSize(14)
              .fontColor('#6B7280')
              .layoutWeight(1)
            Text(this.getSelectedTask().category)
              .fontSize(14)
              .fontColor('#1F2937')
          }
          .width('100%')

          Row() {
            Text('Deadline')
              .fontSize(14)
              .fontColor('#6B7280')
              .layoutWeight(1)
            Text(this.getSelectedTask().deadline)
              .fontSize(14)
              .fontColor('#1F2937')
          }
          .width('100%')

          Row() {
            Text('Estimated Hours')
              .fontSize(14)
              .fontColor('#6B7280')
              .layoutWeight(1)
            Text(this.getSelectedTask().estimatedHours.toString())
              .fontSize(14)
              .fontColor('#1F2937')
          }
          .width('100%')

          Row() {
            Text('Importance')
              .fontSize(14)
              .fontColor('#6B7280')
              .layoutWeight(1)
            Text(this.getSelectedTask().importance.toString())
              .fontSize(14)
              .fontColor('#1F2937')
          }
          .width('100%')

          Row() {
            Text('Priority')
              .fontSize(14)
              .fontColor('#6B7280')
              .layoutWeight(1)
            Text(this.getSelectedTask().priority)
              .fontSize(14)
              .fontColor('#1F2937')
          }
          .width('100%')

          Row() {
            Text('Status')
              .fontSize(14)
              .fontColor('#6B7280')
              .layoutWeight(1)
            Text(this.getSelectedTask().status)
              .fontSize(14)
              .fontColor('#1F2937')
          }
          .width('100%')

          Row() {
            Text('Created At')
              .fontSize(14)
              .fontColor('#6B7280')
              .layoutWeight(1)
            Text(this.getSelectedTask().createdAt)
              .fontSize(14)
              .fontColor('#1F2937')
          }
          .width('100%')

          Text('Notes')
            .fontSize(14)
            .fontColor('#6B7280')

          Text(this.getSelectedTask().notes)
            .fontSize(16)
            .fontColor('#1F2937')
        }
        .width('100%')
        .padding(16)
        .backgroundColor('#FFFFFF')
        .borderRadius(12)
      } else {
        Text('Task not found.')
          .fontSize(16)
          .fontColor('#6B7280')
      }

      Button('Back')
        .width('100%')
        .height(48)
        .onClick(() => {
          router.back();
        })
    }
    .width('100%')
    .height('100%')
    .padding(24)
    .alignItems(HorizontalAlign.Start)
    .backgroundColor('#F7F8FA')
  }
}
