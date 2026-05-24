export const DEFAULT_DEADLINE_TIME: string = '23:59';

const MINUTES_PER_DAY: number = 24 * 60;

function getPriorityLabel(level: number): string {
  if (level >= 2) {
    return 'High';
  }
  if (level === 1) {
    return 'Medium';
  }
  return 'Low';
}

function getBasePriorityLevel(estimatedHours: number, importance: number): number {
  if (importance >= 4 && estimatedHours >= 5) {
    return 2;
  }
  if (importance >= 3 || estimatedHours >= 3) {
    return 1;
  }
  return 0;
}

function getDeadlineBoostLevel(hoursUntilDeadline: number): number {
  if (hoursUntilDeadline >= 0 && hoursUntilDeadline <= 48) {
    return 2;
  }
  if (hoursUntilDeadline >= 0 && hoursUntilDeadline <= 120) {
    return 1;
  }
  return 0;
}

export function padTwoDigits(value: number): string {
  if (value < 10) {
    return '0' + value.toString();
  }
  return value.toString();
}

export function formatDateParts(year: number, month: number, day: number): string {
  return year.toString() + '-' + padTwoDigits(month) + '-' + padTwoDigits(day);
}

export function formatTimeParts(hour: number, minute: number): string {
  return padTwoDigits(hour) + ':' + padTwoDigits(minute);
}

export function parseDeadlineString(deadline: string): Date | undefined {
  const trimmed = deadline.trim();
  if (trimmed.length === 0) {
    return undefined;
  }

  const parts = trimmed.split(' ');
  const datePart = parts[0];
  const timePart = parts.length > 1 ? parts[1] : DEFAULT_DEADLINE_TIME;
  const dateSections = datePart.split('-');
  const timeSections = timePart.split(':');
  if (dateSections.length !== 3 || timeSections.length !== 2) {
    return undefined;
  }

  const year = Number(dateSections[0]);
  const month = Number(dateSections[1]);
  const day = Number(dateSections[2]);
  const hour = Number(timeSections[0]);
  const minute = Number(timeSections[1]);
  if ([year, month, day, hour, minute].some((value: number) => value !== value)) {
    return undefined;
  }

  return new Date(year, month - 1, day, hour, minute, 0, 0);
}

export function getHoursUntilDeadline(deadline: string, nowMs: number = Date.now()): number {
  const targetDate = parseDeadlineString(deadline);
  if (targetDate === undefined) {
    return 999999;
  }
  return (targetDate.getTime() - nowMs) / (60 * 60 * 1000);
}

export function calculateTaskPriority(
  deadline: string,
  estimatedHours: number,
  importance: number,
  nowMs: number = Date.now()
): string {
  const baseLevel = getBasePriorityLevel(estimatedHours, importance);
  const boostedLevel = Math.min(2, baseLevel + getDeadlineBoostLevel(getHoursUntilDeadline(deadline, nowMs)));
  return getPriorityLabel(boostedLevel);
}

export function getNowRoundedToNextMinute(now: Date = new Date()): Date {
  const rounded = new Date(now.getTime());
  if (rounded.getSeconds() > 0 || rounded.getMilliseconds() > 0) {
    rounded.setMinutes(rounded.getMinutes() + 1);
  }
  rounded.setSeconds(0, 0);
  return rounded;
}

export function isSameCalendarDay(left: Date, right: Date): boolean {
  return left.getFullYear() === right.getFullYear() &&
    left.getMonth() === right.getMonth() &&
    left.getDate() === right.getDate();
}

export function getMinutesSinceStartOfDay(date: Date): number {
  return date.getHours() * 60 + date.getMinutes();
}

export function clampMinutesToDay(minutes: number): number {
  if (minutes < 0) {
    return 0;
  }
  if (minutes >= MINUTES_PER_DAY) {
    return MINUTES_PER_DAY - 1;
  }
  return minutes;
}
