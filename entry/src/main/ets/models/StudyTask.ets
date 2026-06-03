export class StudyTask {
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
  pinned: boolean;

  constructor(
    id: number,
    title: string,
    category: string,
    deadline: string,
    estimatedHours: number,
    importance: number,
    priority: string,
    status: string,
    notes: string,
    createdAt: string,
    pinned: boolean = false
  ) {
    this.id = id;
    this.title = title;
    this.category = category;
    this.deadline = deadline;
    this.estimatedHours = estimatedHours;
    this.importance = importance;
    this.priority = priority;
    this.status = status;
    this.notes = notes;
    this.createdAt = createdAt;
    this.pinned = pinned;
  }
}
