import { StudyTask } from '../models/StudyTask';

export const sampleTasks: StudyTask[] = [
  new StudyTask(
    1,
    'Finish interaction design report',
    'Assignment',
    '2026-05-21',
    4,
    5,
    'High',
    'Active',
    'Complete the course report draft and prepare screenshots for the presentation.',
    '2026-05-18'
  ),
  new StudyTask(
    2,
    'Review operating systems notes',
    'Exam',
    '2026-05-25',
    3,
    4,
    'Medium',
    'Active',
    'Focus on process scheduling, memory management, and file system chapters.',
    '2026-05-17'
  ),
  new StudyTask(
    3,
    'Read database indexing chapter',
    'Reading',
    '2026-05-28',
    2,
    2,
    'Low',
    'Active',
    'Summarize B-tree and hash index examples after reading.',
    '2026-05-16'
  ),
  new StudyTask(
    4,
    'Submit project meeting summary',
    'Project',
    '2026-05-18',
    1,
    3,
    'Medium',
    'Completed',
    'Share the weekly group project notes with teammates.',
    '2026-05-15'
  )
];
