import { common } from '@kit.AbilityKit';
import { preferences } from '@kit.ArkData';
import { BusinessError } from '@kit.BasicServicesKit';
import { sampleTasks } from '../data/sampleTasks';
import { StudyTask } from '../models/StudyTask';
import { calculateTaskPriority, formatDateParts, parseDeadlineString, formatTimeParts } from '../utils/DeadlineRules';

const TASKS_STORE_NAME = 'studyflow_tasks';
const TASKS_JSON_KEY = 'tasks_json';
const TASKS_INITIALIZED_KEY = 'tasks_initialized';
export interface AddTaskInput {
  title: string;
  category: string;
  deadline: string;
  estimatedHours: number;
  importance: number;
  notes: string;
}

interface StoredTask {
  id: number;
  title: string;
  category: string;
  deadline: string;
  estimatedHours: number;
  importance: number;
  priority: string;
  status: string;
  notes: string;
  createdAt: string;
  pinned?: boolean;
}

class TaskStore {
  private tasks: StudyTask[];
  private nextId: number;
  private loaded: boolean = false;
  private preferencesStore: preferences.Preferences | undefined = undefined;

  constructor() {
    this.tasks = sampleTasks.slice();
    this.nextId = this.getMaxTaskId() + 1;
  }

  async loadTasks(context: common.UIAbilityContext): Promise<void> {
    const options: preferences.Options = { name: TASKS_STORE_NAME };
    this.preferencesStore = preferences.getPreferencesSync(context, options);

    const initialized = this.preferencesStore.getSync(TASKS_INITIALIZED_KEY, false) as boolean;
    const storedValue = this.preferencesStore.getSync(TASKS_JSON_KEY, '') as string;
    if (!initialized && storedValue.length === 0) {
      this.tasks = sampleTasks.slice();
      this.nextId = this.getMaxTaskId() + 1;
      this.loaded = true;
      await this.saveTasks();
      return;
    }

    if (storedValue.length === 0) {
      this.tasks = [];
      this.nextId = 1;
      this.loaded = true;
      return;
    }

    try {
      const records = JSON.parse(storedValue) as StoredTask[];
      this.tasks = records.map((record: StoredTask) => this.createTaskFromRecord(record));
    } catch (error) {
      this.tasks = sampleTasks.slice();
      this.nextId = this.getMaxTaskId() + 1;
      this.loaded = true;
      await this.saveTasks();
      return;
    }

    this.nextId = this.getMaxTaskId() + 1;
    this.loaded = true;
  }

  async ensureLoaded(context: common.UIAbilityContext): Promise<void> {
    if (this.loaded && this.preferencesStore !== undefined) {
      return;
    }
    await this.loadTasks(context);
  }

  async saveTasks(): Promise<void> {
    if (this.preferencesStore === undefined) {
      return;
    }

    const tasksJson = JSON.stringify(this.tasks);
    this.preferencesStore.putSync(TASKS_INITIALIZED_KEY, true);
    this.preferencesStore.putSync(TASKS_JSON_KEY, tasksJson);
    await new Promise<void>((resolve: () => void) => {
      if (this.preferencesStore === undefined) {
        resolve();
        return;
      }

      this.preferencesStore.flush((err: BusinessError) => {
        if (err) {
          console.error('Failed to save StudyFlow tasks: ' + err.message);
        }
        resolve();
      });
    });
  }

  getTasks(): StudyTask[] {
    return this.tasks.slice();
  }

  getTaskById(id: number): StudyTask | undefined {
    return this.tasks.find((task: StudyTask) => task.id === id);
  }

  async addTask(input: AddTaskInput, context: common.UIAbilityContext): Promise<StudyTask> {
    await this.ensureLoaded(context);

    const task = new StudyTask(
      this.nextId,
      input.title,
      input.category,
      input.deadline,
      input.estimatedHours,
      input.importance,
      calculateTaskPriority(input.deadline, input.estimatedHours, input.importance),
      'Active',
      input.notes,
      formatDateParts(new Date().getFullYear(), new Date().getMonth() + 1, new Date().getDate())
    );

    this.nextId += 1;
    this.tasks.push(task);
    await this.saveTasks();
    return task;
  }

  async updateTask(id: number, input: AddTaskInput, context: common.UIAbilityContext): Promise<StudyTask | undefined> {
    await this.ensureLoaded(context);

    const task = this.getTaskById(id);
    if (task === undefined) {
      return undefined;
    }

    task.title = input.title;
    task.category = input.category;
    task.deadline = input.deadline;
    task.estimatedHours = input.estimatedHours;
    task.importance = input.importance;
    task.notes = input.notes;
    task.priority = calculateTaskPriority(input.deadline, input.estimatedHours, input.importance);
    await this.saveTasks();
    return task;
  }

  async deleteTask(id: number, context: common.UIAbilityContext): Promise<boolean> {
    await this.ensureLoaded(context);

    const taskIndex = this.tasks.findIndex((task: StudyTask) => task.id === id);
    if (taskIndex < 0) {
      return false;
    }

    this.tasks.splice(taskIndex, 1);
    await this.saveTasks();
    return true;
  }

  async toggleTaskStatus(id: number, context: common.UIAbilityContext): Promise<StudyTask | undefined> {
    await this.ensureLoaded(context);

    const task = this.getTaskById(id);
    if (task === undefined) {
      return undefined;
    }

    task.status = task.status === 'Completed' ? 'Active' : 'Completed';
    await this.saveTasks();
    return task;
  }

  async toggleTaskPinned(id: number, context: common.UIAbilityContext): Promise<StudyTask | undefined> {
    await this.ensureLoaded(context);

    const task = this.getTaskById(id);
    if (task === undefined) {
      return undefined;
    }

    task.pinned = !task.pinned;
    await this.saveTasks();
    return task;
  }

  async postponeTaskDeadlineByDays(id: number, days: number, context: common.UIAbilityContext): Promise<StudyTask | undefined> {
    await this.ensureLoaded(context);

    const task = this.getTaskById(id);
    if (task === undefined) {
      return undefined;
    }

    const deadlineDate = parseDeadlineString(task.deadline);
    if (deadlineDate === undefined) {
      return undefined;
    }

    deadlineDate.setDate(deadlineDate.getDate() + days);
    task.deadline = formatDateParts(
      deadlineDate.getFullYear(),
      deadlineDate.getMonth() + 1,
      deadlineDate.getDate()
    ) + ' ' + formatTimeParts(deadlineDate.getHours(), deadlineDate.getMinutes());
    task.priority = calculateTaskPriority(task.deadline, task.estimatedHours, task.importance);
    await this.saveTasks();
    return task;
  }

  private createTaskFromRecord(record: StoredTask): StudyTask {
    return new StudyTask(
      record.id,
      record.title,
      record.category,
      record.deadline,
      record.estimatedHours,
      record.importance,
      record.priority,
      record.status,
      record.notes,
      record.createdAt,
      record.pinned === true
    );
  }

  private getMaxTaskId(): number {
    let maxId = 0;
    this.tasks.forEach((task: StudyTask) => {
      if (task.id > maxId) {
        maxId = task.id;
      }
    });
    return maxId;
  }

}

export const taskStore = new TaskStore();
