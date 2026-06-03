import { common } from '@kit.AbilityKit';
import { router } from '@kit.ArkUI';
import { StandardTopBar } from '../components/StandardTopBar';
import { CategoryChip } from '../components/CategoryChip';
import { CustomInput } from '../components/CustomInput';
import { CustomPickerField } from '../components/CustomPickerField';
import { CustomTextArea } from '../components/CustomTextArea';
import { PrimaryButton } from '../components/PrimaryButton';
import { StudyTask } from '../models/StudyTask';
import { AddTaskInput, taskStore } from '../stores/TaskStore';
import {
  calculateTaskPriority,
  clampMinutesToDay,
  DEFAULT_DEADLINE_TIME,
  formatDateParts,
  formatTimeParts,
  getMinutesSinceStartOfDay,
  getNowRoundedToNextMinute,
  isSameCalendarDay,
  padTwoDigits,
  parseDeadlineString
} from '../utils/DeadlineRules';
import { applySecondaryPageSystemBars } from '../utils/SystemBarColors';
import {
  SF_COLOR_BACKGROUND,
  SF_COLOR_BORDER,
  SF_COLOR_CARD,
  SF_FONT_FAMILY_BODY,
  SF_COLOR_HIGH_BG,
  SF_COLOR_HIGH_TEXT,
  SF_COLOR_LOW_BG,
  SF_COLOR_LOW_TEXT,
  SF_COLOR_MEDIUM_BG,
  SF_COLOR_MEDIUM_TEXT,
  SF_COLOR_MUTED_SURFACE,
  SF_COLOR_MUTED_TEXT,
  SF_COLOR_PRIMARY_ACTION,
  SF_COLOR_PRIMARY_FOREGROUND,
  SF_COLOR_PRIMARY_TEXT,
  SF_COLOR_SECONDARY_TEXT,
  SF_FONT_BODY,
  SF_FONT_META,
  SF_INPUT_HEIGHT,
  SF_RADIUS_BASE,
  SF_RADIUS_PILL,
  SF_SPACE_PAGE
} from '../theme/DesignTokens';

const IMPORTANCE_OPTIONS: string[] = ['1', '2', '3', '4', '5'];

const CATEGORY_ROWS: string[][] = [
  ['Homework', 'Study', 'Reading'],
  ['Personal', 'Exercise']
];

const PRIORITY_PREVIEW_OPTIONS: string[] = ['High', 'Medium', 'Low'];
const CALENDAR_WEEKDAY_LABELS: string[] = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
const QUICK_TIME_ROWS: string[][] = [
  ['09:00', '14:00'],
  ['18:00', '23:59']
];
const STEPPER_BUTTON_SIZE: number = 32;

interface CalendarCell {
  key: string;
  year: number;
  month: number;
  day: number;
  label: string;
  isEmpty: boolean;
}

interface TaskFormParams {
  mode?: string;
  taskId?: number | string;
  source?: string;
}

@Entry
@Component
struct AddTaskPage {
  @State formMode: 'add' | 'edit' = 'add';
  @State sourcePage: string = '';
  @State editTaskId: number = 0;
  @State isInitializing: boolean = false;
  @State editTaskMissing: boolean = false;
  @State title: string = '';
  @State category: string = 'Homework';
  @State selectedDate: string = '';
  @State selectedTime: string = '';
  @State estimatedHours: string = '1';
  @State importance: string = '3';
  @State notes: string = '';
  @State showDateDialog: boolean = false;
  @State showTimeDialog: boolean = false;
  @State calendarMonthDate: Date = new Date(new Date().getFullYear(), new Date().getMonth(), 1);
  @State draftHour: number = 23;
  @State draftMinute: number = 59;

  aboutToAppear(): void {
    applySecondaryPageSystemBars(this.getAbilityContext());
    void this.initializeForm();
  }

  onPageShow(): void {
    applySecondaryPageSystemBars(this.getAbilityContext());
  }

  private async initializeForm(): Promise<void> {
    this.isInitializing = true;
    this.editTaskMissing = false;
    this.resetFormState();

    const params = router.getParams() as TaskFormParams;
    this.sourcePage = params?.source !== undefined ? params.source : '';
    const taskId = this.resolveTaskId(params?.taskId);
    const isEditMode = params !== undefined && params.mode === 'edit' && taskId !== undefined;
    this.formMode = isEditMode ? 'edit' : 'add';
    this.editTaskId = isEditMode && taskId !== undefined ? taskId : 0;

    if (this.formMode === 'edit') {
      await taskStore.loadTasks(this.getAbilityContext());
      const task = taskStore.getTaskById(this.editTaskId);
      if (task === undefined) {
        this.editTaskMissing = true;
        this.isInitializing = false;
        return;
      }
      this.prefillForm(task);
    }

    this.isInitializing = false;
  }

  private canSave(): boolean {
    return !this.isInitializing && !this.editTaskMissing && this.title.trim().length > 0;
  }

  private parseNumber(value: string): number {
    const parsed = Number(value);
    if (parsed !== parsed) {
      return 0;
    }
    return parsed;
  }

  private getAbilityContext(): common.UIAbilityContext {
    return getContext(this) as common.UIAbilityContext;
  }

  private resolveTaskId(value: number | string | undefined): number | undefined {
    if (typeof value === 'number') {
      return value > 0 ? value : undefined;
    }
    if (typeof value === 'string') {
      const parsed = Number(value);
      return parsed > 0 ? parsed : undefined;
    }
    return undefined;
  }

  private resetFormState(): void {
    this.title = '';
    this.category = 'Homework';
    this.selectedDate = '';
    this.selectedTime = '';
    this.estimatedHours = '1';
    this.importance = '3';
    this.notes = '';
    this.showDateDialog = false;
    this.showTimeDialog = false;
    this.calendarMonthDate = new Date(new Date().getFullYear(), new Date().getMonth(), 1);
    this.draftHour = 23;
    this.draftMinute = 59;
  }

  private prefillForm(task: StudyTask): void {
    this.title = task.title;
    this.category = task.category;
    this.estimatedHours = task.estimatedHours.toString();
    this.importance = task.importance.toString();
    this.notes = task.notes;
    this.showDateDialog = false;
    this.showTimeDialog = false;

    const deadlineDate = parseDeadlineString(task.deadline);
    if (deadlineDate !== undefined) {
      this.selectedDate = formatDateParts(deadlineDate.getFullYear(), deadlineDate.getMonth() + 1, deadlineDate.getDate());
      this.selectedTime = formatTimeParts(deadlineDate.getHours(), deadlineDate.getMinutes());
      this.calendarMonthDate = new Date(deadlineDate.getFullYear(), deadlineDate.getMonth(), 1);
      this.draftHour = deadlineDate.getHours();
      this.draftMinute = deadlineDate.getMinutes();
    } else {
      this.selectedDate = '';
      this.selectedTime = '';
      this.draftHour = 23;
      this.draftMinute = 59;
    }
  }

  private getPageTitle(): string {
    return this.formMode === 'edit' ? 'Edit Task' : 'Add New Task';
  }

  private getPrimaryActionLabel(): string {
    return this.formMode === 'edit' ? 'Save Changes' : 'Create Task';
  }

  private navigateBack(): void {
    router.back();
  }

  private async saveTask(): Promise<void> {
    if (!this.canSave()) {
      return;
    }

    this.commitDraftTimeSelection();
    const input: AddTaskInput = {
      title: this.title.trim(),
      category: this.category,
      deadline: this.getDeadlineValueForSave(),
      estimatedHours: this.parseNumber(this.estimatedHours),
      importance: this.parseNumber(this.importance),
      notes: this.notes.trim()
    };

    if (this.formMode === 'edit') {
      const updatedTask = await taskStore.updateTask(this.editTaskId, input, this.getAbilityContext());
      if (updatedTask === undefined) {
        this.editTaskMissing = true;
        return;
      }
      router.back();
      return;
    }

    await taskStore.addTask(input, this.getAbilityContext());
    if (this.sourcePage === 'taskList') {
      router.back();
      return;
    }
    router.replaceUrl({ url: 'pages/TaskListPage' });
  }

  private getDeadlineValueForSave(): string {
    if (this.selectedDate.length === 0) {
      return '';
    }
    return this.selectedDate + ' ' + this.getResolvedTime();
  }

  private getResolvedTime(): string {
    if (this.showTimeDialog && this.selectedDate.length > 0) {
      return this.getDraftTimeText();
    }
    if (this.selectedTime.length > 0) {
      return this.selectedTime;
    }
    if (this.isSelectedDateToday()) {
      return this.getMinimumAllowedTimeText();
    }
    return DEFAULT_DEADLINE_TIME;
  }

  private getPreviewPriority(): string {
    return calculateTaskPriority(
      this.getDeadlineValueForSave(),
      this.parseNumber(this.estimatedHours),
      this.parseNumber(this.importance)
    );
  }

  private openDatePicker(): void {
    const current = this.getCurrentDateSelection();
    this.calendarMonthDate = new Date(current.getFullYear(), current.getMonth(), 1);
    this.showTimeDialog = false;
    this.showDateDialog = true;
  }

  private closeDatePicker(): void {
    this.showDateDialog = false;
  }

  private applyDateSelection(cell: CalendarCell): void {
    if (cell.isEmpty || this.isPastCalendarDate(cell.year, cell.month, cell.day)) {
      return;
    }
    const nextDate = cell.key;
    this.selectedDate = nextDate;
    this.syncTimeSelectionWithSelectedDate();
  }

  private confirmDateSelection(): void {
    if (this.selectedDate.length === 0) {
      return;
    }
    this.showDateDialog = false;
  }

  private openTimePicker(): void {
    if (this.selectedDate.length === 0) {
      return;
    }
    const current = this.getCurrentTimeSelection();
    this.draftHour = current.getHours();
    this.draftMinute = current.getMinutes();
    this.commitDraftTimeSelection();
    this.showDateDialog = false;
    this.showTimeDialog = true;
  }

  private closeTimePicker(): void {
    this.showTimeDialog = false;
  }

  private commitDraftTimeSelection(): void {
    if (this.selectedDate.length === 0) {
      return;
    }
    this.selectedTime = this.getDraftTimeText();
  }

  private applySelectedTime(hour: number, minute: number): void {
    let totalMinutes = clampMinutesToDay(hour * 60 + minute);
    const minimumAllowedMinutes = this.getMinimumAllowedMinutes();
    if (minimumAllowedMinutes !== undefined && totalMinutes < minimumAllowedMinutes) {
      totalMinutes = minimumAllowedMinutes;
    }

    this.draftHour = Math.floor(totalMinutes / 60);
    this.draftMinute = totalMinutes % 60;
    this.commitDraftTimeSelection();
  }

  private adjustHour(delta: number): void {
    this.applySelectedTime(this.draftHour + delta, this.draftMinute);
  }

  private adjustMinute(delta: number): void {
    this.applySelectedTime(this.draftHour, this.draftMinute + delta);
  }

  private applyQuickTime(time: string): void {
    const parts = time.split(':');
    if (parts.length !== 2) {
      return;
    }

    const hour = Number(parts[0]);
    const minute = Number(parts[1]);
    if ([hour, minute].some((value: number) => value !== value)) {
      return;
    }
    if (!this.isQuickTimeEnabled(time)) {
      return;
    }

    this.applySelectedTime(hour, minute);
    this.showTimeDialog = false;
  }

  private getCurrentDateSelection(): Date {
    const current = parseDeadlineString(this.getDeadlineValueForSave());
    if (current !== undefined) {
      return current;
    }
    return getNowRoundedToNextMinute();
  }

  private getCurrentTimeSelection(): Date {
    const current = parseDeadlineString(this.getDeadlineValueForSave());
    if (current !== undefined) {
      if (this.isSelectedDateToday()) {
        const minimumAllowedMinutes = this.getMinimumAllowedMinutes();
        if (minimumAllowedMinutes !== undefined &&
          getMinutesSinceStartOfDay(current) < minimumAllowedMinutes) {
          return this.createTimeDate(minimumAllowedMinutes);
        }
      }
      return current;
    }
    if (this.isSelectedDateToday()) {
      const minimumAllowedMinutes = this.getMinimumAllowedMinutes();
      if (minimumAllowedMinutes !== undefined) {
        return this.createTimeDate(minimumAllowedMinutes);
      }
    }
    return new Date(2000, 0, 1, 23, 59, 0, 0);
  }

  private createTimeDate(totalMinutes: number): Date {
    const normalizedMinutes = clampMinutesToDay(totalMinutes);
    const hour = Math.floor(normalizedMinutes / 60);
    const minute = normalizedMinutes % 60;
    return new Date(2000, 0, 1, hour, minute, 0, 0);
  }

  private getDraftTimeText(): string {
    return formatTimeParts(this.draftHour, this.draftMinute);
  }

  private getDraftTotalMinutes(): number {
    return this.draftHour * 60 + this.draftMinute;
  }

  private getMinimumAllowedTimeText(): string {
    const minimumAllowedMinutes = this.getMinimumAllowedMinutes();
    if (minimumAllowedMinutes === undefined) {
      return DEFAULT_DEADLINE_TIME;
    }
    return formatTimeParts(
      Math.floor(minimumAllowedMinutes / 60),
      minimumAllowedMinutes % 60
    );
  }

  private getSelectedDateAsDate(): Date | undefined {
    if (this.selectedDate.length === 0) {
      return undefined;
    }
    return parseDeadlineString(this.selectedDate + ' 00:00');
  }

  private isSelectedDateToday(): boolean {
    const selectedDate = this.getSelectedDateAsDate();
    if (selectedDate === undefined) {
      return false;
    }
    return isSameCalendarDay(selectedDate, getNowRoundedToNextMinute());
  }

  private getMinimumAllowedMinutes(): number | undefined {
    if (!this.isSelectedDateToday()) {
      return undefined;
    }
    return getMinutesSinceStartOfDay(getNowRoundedToNextMinute());
  }

  private syncTimeSelectionWithSelectedDate(): void {
    const minimumAllowedMinutes = this.getMinimumAllowedMinutes();
    if (minimumAllowedMinutes === undefined) {
      if (this.selectedTime.length === 0) {
        this.draftHour = 23;
        this.draftMinute = 59;
      }
      return;
    }

    const currentTime = this.selectedTime.length > 0
      ? parseDeadlineString(this.selectedDate + ' ' + this.selectedTime)
      : undefined;
    if (currentTime === undefined || getMinutesSinceStartOfDay(currentTime) < minimumAllowedMinutes) {
      this.applySelectedTime(
        Math.floor(minimumAllowedMinutes / 60),
        minimumAllowedMinutes % 60
      );
      return;
    }

    this.draftHour = currentTime.getHours();
    this.draftMinute = currentTime.getMinutes();
  }

  private isPastCalendarDate(year: number, month: number, day: number): boolean {
    const selectedDate = new Date(year, month - 1, day, 0, 0, 0, 0);
    const today = getNowRoundedToNextMinute();
    const todayStart = new Date(today.getFullYear(), today.getMonth(), today.getDate(), 0, 0, 0, 0);
    return selectedDate.getTime() < todayStart.getTime();
  }

  private isQuickTimeEnabled(time: string): boolean {
    if (!this.isSelectedDateToday()) {
      return true;
    }

    const parts = time.split(':');
    if (parts.length !== 2) {
      return false;
    }
    const hour = Number(parts[0]);
    const minute = Number(parts[1]);
    if ([hour, minute].some((value: number) => value !== value)) {
      return false;
    }
    const minimumAllowedMinutes = this.getMinimumAllowedMinutes();
    if (minimumAllowedMinutes === undefined) {
      return true;
    }
    return hour * 60 + minute >= minimumAllowedMinutes;
  }

  private isQuickTimeSelected(time: string): boolean {
    return this.getResolvedTime() === time && this.isQuickTimeEnabled(time);
  }

  private canDecreaseHour(): boolean {
    const minimumAllowedMinutes = this.getMinimumAllowedMinutes();
    if (minimumAllowedMinutes === undefined) {
      return this.getDraftTotalMinutes() > 0;
    }
    return this.getDraftTotalMinutes() - 60 >= minimumAllowedMinutes;
  }

  private canDecreaseMinute(): boolean {
    const minimumAllowedMinutes = this.getMinimumAllowedMinutes();
    if (minimumAllowedMinutes === undefined) {
      return this.getDraftTotalMinutes() > 0;
    }
    return this.getDraftTotalMinutes() - 1 >= minimumAllowedMinutes;
  }

  private getPriorityPreviewBackground(priority: string): string {
    const previewPriority = this.getPreviewPriority();
    if (previewPriority !== priority) {
      return SF_COLOR_MUTED_SURFACE;
    }

    if (priority === 'High') {
      return SF_COLOR_HIGH_BG;
    }
    if (priority === 'Medium') {
      return SF_COLOR_MEDIUM_BG;
    }
    return SF_COLOR_LOW_BG;
  }

  private getPriorityPreviewTextColor(priority: string): string {
    const previewPriority = this.getPreviewPriority();
    if (previewPriority !== priority) {
      return SF_COLOR_MUTED_TEXT;
    }

    if (priority === 'High') {
      return SF_COLOR_HIGH_TEXT;
    }
    if (priority === 'Medium') {
      return SF_COLOR_MEDIUM_TEXT;
    }
    return SF_COLOR_LOW_TEXT;
  }

  private getDateFieldText(): string {
    if (this.selectedDate.length > 0) {
      return this.selectedDate;
    }
    return 'Select date';
  }

  private getTimeFieldText(): string {
    if (this.selectedDate.length === 0) {
      return 'Select date first';
    }
    if (this.showTimeDialog) {
      return this.getDraftTimeText();
    }
    if (this.selectedTime.length > 0) {
      return this.selectedTime;
    }
    if (this.isSelectedDateToday()) {
      return this.getMinimumAllowedTimeText();
    }
    return DEFAULT_DEADLINE_TIME;
  }

  private getTimeFieldTextColor(): string {
    if (this.selectedDate.length === 0) {
      return SF_COLOR_MUTED_TEXT;
    }
    if (this.showTimeDialog) {
      return SF_COLOR_PRIMARY_TEXT;
    }
    if (this.selectedTime.length > 0) {
      return SF_COLOR_PRIMARY_TEXT;
    }
    return SF_COLOR_SECONDARY_TEXT;
  }

  private getCalendarMonthLabel(): string {
    return this.calendarMonthDate.getFullYear().toString() + '-' +
      padTwoDigits(this.calendarMonthDate.getMonth() + 1);
  }

  private changeCalendarMonth(offset: number): void {
    this.calendarMonthDate = new Date(
      this.calendarMonthDate.getFullYear(),
      this.calendarMonthDate.getMonth() + offset,
      1
    );
  }

  private getCalendarCells(): CalendarCell[] {
    const cells: CalendarCell[] = [];
    const firstDate = new Date(
      this.calendarMonthDate.getFullYear(),
      this.calendarMonthDate.getMonth(),
      1
    );
    const startWeekday = firstDate.getDay();
    const daysInMonth = new Date(
      this.calendarMonthDate.getFullYear(),
      this.calendarMonthDate.getMonth() + 1,
      0
    ).getDate();

    for (let index = 0; index < startWeekday; index += 1) {
      cells.push({
        key: 'blank-' + index.toString(),
        year: 0,
        month: 0,
        day: 0,
        label: '',
        isEmpty: true
      });
    }

    for (let day = 1; day <= daysInMonth; day += 1) {
      const dateValue = formatDateParts(
        this.calendarMonthDate.getFullYear(),
        this.calendarMonthDate.getMonth() + 1,
        day
      );
      cells.push({
        key: dateValue,
        year: this.calendarMonthDate.getFullYear(),
        month: this.calendarMonthDate.getMonth() + 1,
        day: day,
        label: day.toString(),
        isEmpty: false
      });
    }

    while (cells.length % 7 !== 0) {
      cells.push({
        key: 'tail-' + cells.length.toString(),
        year: 0,
        month: 0,
        day: 0,
        label: '',
        isEmpty: true
      });
    }

    return cells;
  }

  private getCalendarRows(): CalendarCell[][] {
    const rows: CalendarCell[][] = [];
    const cells = this.getCalendarCells();
    for (let index = 0; index < cells.length; index += 7) {
      rows.push(cells.slice(index, index + 7));
    }
    return rows;
  }

  private isCalendarCellSelected(cell: CalendarCell): boolean {
    return !cell.isEmpty && this.selectedDate === formatDateParts(cell.year, cell.month, cell.day);
  }

  private isCalendarCellDisabled(cell: CalendarCell): boolean {
    return cell.isEmpty || this.isPastCalendarDate(cell.year, cell.month, cell.day);
  }

  @Builder
  private buildFieldLabel(label: string) {
    Row() {
      Text(label)
        .fontSize(SF_FONT_META)
        .fontWeight(FontWeight.Medium)
        .fontFamily(SF_FONT_FAMILY_BODY)
        .fontColor(SF_COLOR_PRIMARY_TEXT)
    }
    .width('100%')
    .justifyContent(FlexAlign.Start)
  }

  @Builder
  private buildPriorityPreviewChip(priority: string) {
    Text(priority)
      .height(36)
      .fontSize(SF_FONT_META)
      .fontWeight(FontWeight.Medium)
      .fontFamily(SF_FONT_FAMILY_BODY)
      .fontColor(this.getPriorityPreviewTextColor(priority))
      .textAlign(TextAlign.Center)
      .padding({
        left: 16,
        right: 16
      })
      .backgroundColor(this.getPriorityPreviewBackground(priority))
      .borderRadius(SF_RADIUS_PILL)
  }

  @Builder
  private buildMiniActionButton(label: string, onTap: () => void, size: number = 36, enabled: boolean = true) {
    Text(label)
      .width(size)
      .height(size)
      .fontSize(18)
      .fontWeight(FontWeight.Medium)
      .fontFamily(SF_FONT_FAMILY_BODY)
      .fontColor(enabled ? SF_COLOR_PRIMARY_ACTION : SF_COLOR_MUTED_TEXT)
      .textAlign(TextAlign.Center)
      .backgroundColor(SF_COLOR_BACKGROUND)
      .borderRadius(12)
      .border({
        width: 1,
        color: SF_COLOR_BORDER
      })
      .opacity(enabled ? 1 : 0.45)
      .onClick(() => {
        if (enabled) {
          onTap();
        }
      })
  }

  @Builder
  private buildInlineDoneButton(onTap: () => void) {
    Text('Done')
      .height(36)
      .padding({
        left: 12,
        right: 12
      })
      .fontSize(SF_FONT_META)
      .fontWeight(FontWeight.Medium)
      .fontFamily(SF_FONT_FAMILY_BODY)
      .fontColor(SF_COLOR_PRIMARY_FOREGROUND)
      .backgroundColor(SF_COLOR_PRIMARY_ACTION)
      .borderRadius(12)
      .onClick(() => {
        onTap();
      })
  }

  @Builder
  private buildCalendarCell(cell: CalendarCell) {
    if (cell.isEmpty) {
      Text('')
        .width(40)
        .height(40)
    } else {
      Text(cell.label)
        .width(40)
        .height(40)
        .fontSize(SF_FONT_META)
        .fontWeight(this.isCalendarCellSelected(cell) ? FontWeight.Medium : FontWeight.Regular)
        .fontFamily(SF_FONT_FAMILY_BODY)
        .fontColor(this.isCalendarCellDisabled(cell) ? SF_COLOR_MUTED_TEXT :
          (this.isCalendarCellSelected(cell) ? SF_COLOR_PRIMARY_FOREGROUND : SF_COLOR_PRIMARY_TEXT))
        .textAlign(TextAlign.Center)
        .backgroundColor(this.isCalendarCellSelected(cell) ? SF_COLOR_PRIMARY_ACTION : SF_COLOR_CARD)
        .borderRadius(20)
        .opacity(this.isCalendarCellDisabled(cell) ? 0.45 : 1)
        .onClick(() => {
          if (!this.isCalendarCellDisabled(cell)) {
            this.applyDateSelection(cell);
          }
        })
    }
  }

  @Builder
  private buildInlineDateSelector() {
    Column({ space: 16 }) {
      Row() {
        this.buildMiniActionButton('<', () => {
          this.changeCalendarMonth(-1);
        })

        Text(this.getCalendarMonthLabel())
          .fontSize(SF_FONT_BODY)
          .fontWeight(FontWeight.Medium)
          .fontFamily(SF_FONT_FAMILY_BODY)
          .fontColor(SF_COLOR_PRIMARY_TEXT)

        Row({ space: 8 }) {
          this.buildMiniActionButton('>', () => {
            this.changeCalendarMonth(1);
          })

          this.buildInlineDoneButton(() => {
            this.confirmDateSelection();
          })
        }
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)

      Row({ space: 8 }) {
        ForEach(CALENDAR_WEEKDAY_LABELS, (label: string) => {
          Text(label)
            .width(40)
            .fontSize(12)
            .fontFamily(SF_FONT_FAMILY_BODY)
            .fontColor(SF_COLOR_SECONDARY_TEXT)
            .textAlign(TextAlign.Center)
        }, (label: string) => label)
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)

      Column({ space: 8 }) {
        ForEach(this.getCalendarRows(), (row: CalendarCell[]) => {
          Row({ space: 8 }) {
            ForEach(row, (item: CalendarCell) => {
              this.buildCalendarCell(item)
            }, (item: CalendarCell) => item.key)
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)
        }, (row: CalendarCell[]) => row.map((item: CalendarCell) => item.key).join('|'))
      }
      .width('100%')

      if (this.selectedDate.length > 0) {
        Text('Selected: ' + this.selectedDate)
          .fontSize(SF_FONT_META)
          .fontFamily(SF_FONT_FAMILY_BODY)
          .fontColor(SF_COLOR_SECONDARY_TEXT)
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(SF_COLOR_CARD)
    .borderRadius(SF_RADIUS_BASE)
    .border({
      width: 1,
      color: SF_COLOR_BORDER
    })
  }

  @Builder
  private buildTimeQuickChip(label: string) {
    Text(label)
      .height(36)
      .padding({
        left: 12,
        right: 12
      })
      .fontSize(SF_FONT_META)
      .fontWeight(FontWeight.Medium)
      .fontFamily(SF_FONT_FAMILY_BODY)
      .fontColor(this.isQuickTimeSelected(label) ? SF_COLOR_PRIMARY_FOREGROUND :
        (this.isQuickTimeEnabled(label) ? SF_COLOR_PRIMARY_ACTION : SF_COLOR_MUTED_TEXT))
      .backgroundColor(this.isQuickTimeSelected(label) ? SF_COLOR_PRIMARY_ACTION : SF_COLOR_BACKGROUND)
      .borderRadius(SF_RADIUS_PILL)
      .border({
        width: 1,
        color: this.isQuickTimeSelected(label) ? SF_COLOR_PRIMARY_ACTION : SF_COLOR_BORDER
      })
      .opacity(this.isQuickTimeEnabled(label) ? 1 : 0.45)
      .onClick(() => {
        if (this.isQuickTimeEnabled(label)) {
          this.applyQuickTime(label);
        }
      })
  }

  @Builder
  private buildTimeStepper(label: string, isHour: boolean) {
    Column({ space: 10 }) {
      Text(label)
        .fontSize(SF_FONT_META)
        .fontFamily(SF_FONT_FAMILY_BODY)
        .fontColor(SF_COLOR_SECONDARY_TEXT)
        .width('100%')
        .textAlign(TextAlign.Center)

      Row() {
        this.buildMiniActionButton('-', () => {
          if (isHour) {
            this.adjustHour(-1);
          } else {
            this.adjustMinute(-1);
          }
        }, STEPPER_BUTTON_SIZE, isHour ? this.canDecreaseHour() : this.canDecreaseMinute())

        Text(isHour ? padTwoDigits(this.draftHour) : padTwoDigits(this.draftMinute))
          .width(48)
          .fontSize(20)
          .fontWeight(FontWeight.Medium)
          .fontFamily(SF_FONT_FAMILY_BODY)
          .fontColor(SF_COLOR_PRIMARY_TEXT)
          .textAlign(TextAlign.Center)

        this.buildMiniActionButton('+', () => {
          if (isHour) {
            this.adjustHour(1);
          } else {
            this.adjustMinute(1);
          }
        }, STEPPER_BUTTON_SIZE)
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)
    }
    .width('100%')
    .layoutWeight(1)
  }

  @Builder
  private buildInlineTimeSelector() {
    Column({ space: 16 }) {
      Row() {
        Text('Set time')
          .fontSize(SF_FONT_BODY)
          .fontWeight(FontWeight.Medium)
          .fontFamily(SF_FONT_FAMILY_BODY)
          .fontColor(SF_COLOR_PRIMARY_TEXT)

        this.buildInlineDoneButton(() => {
          this.closeTimePicker();
        })
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)

      Row({ space: 16 }) {
        this.buildTimeStepper('Hour', true)

        this.buildTimeStepper('Minute', false)
      }
      .width('100%')

      Column({ space: 8 }) {
        ForEach(QUICK_TIME_ROWS, (timeRow: string[]) => {
          Row({ space: 8 }) {
            ForEach(timeRow, (time: string) => {
              this.buildTimeQuickChip(time)
            }, (time: string) => time)
          }
          .width('100%')
        }, (timeRow: string[]) => timeRow.join('-'))
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor(SF_COLOR_CARD)
    .borderRadius(SF_RADIUS_BASE)
    .border({
      width: 1,
      color: SF_COLOR_BORDER
    })
  }

  build() {
    Column() {
        StandardTopBar({
          title: this.getPageTitle(),
          onBack: () => {
            this.navigateBack();
          }
        })

        Scroll() {
          Column({ space: 24 }) {
            if (this.isInitializing) {
              Text('Loading task...')
                .fontSize(SF_FONT_BODY)
                .fontFamily(SF_FONT_FAMILY_BODY)
                .fontColor(SF_COLOR_SECONDARY_TEXT)
            } else if (this.editTaskMissing) {
              Text('Task not found.')
                .fontSize(SF_FONT_BODY)
                .fontFamily(SF_FONT_FAMILY_BODY)
                .fontColor(SF_COLOR_SECONDARY_TEXT)
            } else {
              Column({ space: 8 }) {
                this.buildFieldLabel('Task Title')

                CustomInput({
                  value: this.title,
                  placeholder: 'e.g., Complete Math Assignment',
                  onChange: (value: string) => {
                    this.title = value;
                  }
                })
              }
              .width('100%')
              .alignItems(HorizontalAlign.Start)

              Column({ space: 8 }) {
                this.buildFieldLabel('Description')

                CustomTextArea({
                  value: this.notes,
                  placeholder: 'Add more details about this task...',
                  onChange: (value: string) => {
                    this.notes = value;
                  }
                })
              }
              .width('100%')
              .alignItems(HorizontalAlign.Start)

              Column({ space: 8 }) {
                this.buildFieldLabel('Estimated Hours')

                CustomInput({
                  value: this.estimatedHours,
                  placeholder: 'e.g., 2',
                  onChange: (value: string) => {
                    this.estimatedHours = value;
                  }
                })
              }
              .width('100%')
              .alignItems(HorizontalAlign.Start)

              Column({ space: 12 }) {
                this.buildFieldLabel('Importance')

                Row({ space: 8 }) {
                  ForEach(IMPORTANCE_OPTIONS, (value: string) => {
                    CategoryChip({
                      label: value,
                      isSelected: this.importance === value,
                      onSelect: () => {
                        this.importance = value;
                      }
                    })
                  }, (value: string) => value)
                }
                .width('100%')
                .alignItems(VerticalAlign.Center)
              }
              .width('100%')
              .alignItems(HorizontalAlign.Start)

              Column({ space: 12 }) {
                this.buildFieldLabel('Category')

                Column({ space: 8 }) {
                  ForEach(CATEGORY_ROWS, (categoryRow: string[]) => {
                    Row({ space: 8 }) {
                      ForEach(categoryRow, (value: string) => {
                        CategoryChip({
                          label: value,
                          isSelected: this.category === value,
                          onSelect: () => {
                            this.category = value;
                          }
                        })
                      }, (value: string) => value)
                    }
                    .width('100%')
                  }, (categoryRow: string[]) => categoryRow.join('-'))
                }
                .width('100%')
                .alignItems(HorizontalAlign.Start)
              }
              .width('100%')
              .alignItems(HorizontalAlign.Start)

              Column({ space: 8 }) {
                this.buildFieldLabel('Deadline')

                Row({ space: 12 }) {
                  CustomPickerField({
                    text: this.getDateFieldText(),
                    textColor: this.selectedDate.length > 0 ? SF_COLOR_PRIMARY_TEXT : SF_COLOR_SECONDARY_TEXT,
                    leadingIcon: 'calendar',
                    onTap: () => {
                      this.openDatePicker();
                    }
                  })
                    .layoutWeight(1)

                  CustomPickerField({
                    text: this.getTimeFieldText(),
                    textColor: this.getTimeFieldTextColor(),
                    isEnabled: this.selectedDate.length > 0,
                    leadingIcon: 'clock',
                    onTap: () => {
                      if (this.selectedDate.length > 0) {
                        this.openTimePicker();
                      }
                    }
                  })
                    .layoutWeight(1)
                }
                .width('100%')

                if (this.showDateDialog) {
                  this.buildInlineDateSelector()
                }

                if (this.showTimeDialog) {
                  this.buildInlineTimeSelector()
                }
              }
              .width('100%')
              .alignItems(HorizontalAlign.Start)

              Column({ space: 12 }) {
                this.buildFieldLabel('Priority')

                Row({ space: 8 }) {
                  ForEach(PRIORITY_PREVIEW_OPTIONS, (priority: string) => {
                    this.buildPriorityPreviewChip(priority)
                  }, (priority: string) => priority)
                }
                .width('100%')
              }
              .width('100%')
              .alignItems(HorizontalAlign.Start)
            }
          }
          .width('100%')
          .padding({
            left: SF_SPACE_PAGE,
            right: SF_SPACE_PAGE,
            top: 24,
            bottom: 32
          })
          .alignItems(HorizontalAlign.Start)
        }
        .layoutWeight(1)
        .width('100%')

        Row({ space: 12 }) {
          PrimaryButton({
            label: 'Cancel',
            variant: 'secondary',
            onAction: () => {
              this.navigateBack();
            }
          })
            .width(104)

          PrimaryButton({
            label: this.getPrimaryActionLabel(),
            isEnabled: this.canSave(),
            onAction: () => {
              this.saveTask();
            }
          })
            .layoutWeight(1)
        }
        .width('100%')
        .height(101)
        .padding({
          left: SF_SPACE_PAGE,
          right: SF_SPACE_PAGE,
          top: 25,
          bottom: 24
        })
        .alignItems(VerticalAlign.Top)
        .backgroundColor(SF_COLOR_BACKGROUND)
        .border({
          width: {
            top: 1
          },
          color: SF_COLOR_BORDER
        })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(SF_COLOR_BACKGROUND)
  }
}
