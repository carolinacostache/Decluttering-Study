# Decluttering Study

A student productivity and study management app built with **SwiftUI** and **SwiftData**.

Decluttering Study is designed to help students organize their university workload, manage assignments, track deadlines, and stay focused through a course-based task management system.

## Project Overview

The app is inspired by Kanban-style productivity tools, with a focus on making academic organization simple and accessible on iPhone.

### Main Navigation

The application is organized into five main sections:

- **Home** – Dashboard with workload overview, courses, and upcoming deadlines.
- **Boards** – Task management organized by status and course.
- **Calendar** – Calendar-based overview of deadlines.
- **Focus** – Dedicated focus and Pomodoro timer area.
- **Stats** – Statistics and productivity tracking.

## Technologies

- **Swift** – Main programming language.
- **SwiftUI** – User interface development.
- **SwiftData** – Local data persistence.
- **Charts** – Workload visualization.
- **MVVM-inspired architecture** – Separation of application responsibilities.

## Implemented Features

### 1. Course Management

- Create new courses.
- Edit course information:
  - Course name
  - Semester
  - Description/details
  - Course colour
- Delete courses with a confirmation dialog.
- Automatically delete associated tasks and subtasks when a course is deleted.
- Display individual course progress.
- Show completed tasks compared to total tasks.

### 2. Dashboard

- Workload overview using a chart.
- Visual overview of task distribution by status.
- Course cards with individual progress indicators.
- Quick access to course boards.
- Upcoming deadlines.
- Overdue task tracking.
- Quick course creation and management.

### 3. Task Management

Tasks currently support:

- Task title.
- Additional notes and descriptions.
- Course assignment (optional).
- Priority levels:
  - Low
  - Medium
  - High
- Task statuses:
  - Backlog
  - To Do
  - In Progress
  - Review
  - Done
- Optional due dates.
- Expected Pomodoro sessions.
- Subtasks.

### 4. Kanban Boards

- Five task columns corresponding to task statuses.
- Separate boards for individual courses.
- All Tasks view containing tasks across courses, including unassigned tasks.
- Drag-and-drop task reordering.
- Drag-and-drop movement between status columns.
- Multiple sorting options:
  - Custom (drag and drop)
  - Alphabetical
  - Deadline date
  - Date created
- Open individual tasks to view and edit their details.
- Automatically preselect the current course when creating a task from a course-specific board.

### 5. Task Details

- Edit task title and notes.
- Change task status and priority.
- Add, manage, and complete subtasks.
- Assign or change the associated course.
- Remove course assignment.
- Enable or disable due dates.
- Start a focus session.
- Delete tasks with a confirmation dialog.
- Automatically delete subtasks when their parent task is deleted.

### 6. Pomodoro / Focus

- Pomodoro timer integration.
- Associate focus sessions with individual tasks.
- Track expected and completed Pomodoro sessions.

## Data Models

The application currently uses three main SwiftData models:

| Model | Responsibility |
|---|---|
| `Course` | Stores course information and associated tasks. |
| `Task` | Stores task details, status, priority, deadlines and Pomodoro information. |
| `Subtask` | Stores individual checklist items associated with tasks. |

Relationships use SwiftData's cascade deletion rules to maintain data consistency.

## Project Structure

The project is organized into the following main areas:

```text
Decluttering Study/
│
├── App/
│   ├── AppTabView.swift
│   └── Decluttering_StudyApp.swift
│
├── Models/
│   ├── Course.swift
│   ├── Task.swift
│   ├── TaskStatus.swift
│   └── Subtask.swift
│
├── Services/
│
├── ViewModels/
│   ├── CourseViewModel.swift
│   └── DashboardViewModel.swift
│
├── Views/
│   ├── DashboardView.swift
│   ├── BoardsView.swift
│   ├── CalendarView.swift
│   ├── FocusView.swift
│   └── StatisticsView.swift
│
├── AddCourseView.swift
├── AddTaskView.swift
├── EditCourseView.swift
├── TaskDetailView.swift
├── SubtaskView.swift
├── PomodoroManager.swift
└── PomodoroTimerView.swift
```

*The structure may evolve as development continues.*

## Planned Features

The following features are planned for future development:

- [ ] Improve task management and editing.
- [ ] Improve subtask organization.
- [ ] Calendar functionality and deadline visualization.
- [ ] More detailed productivity statistics.
- [ ] Improved Pomodoro tracking and session history.
- [ ] Notifications and deadline reminders.
- [ ] Search and task filtering.
- [ ] Task labels and categories.
- [ ] Attachments, PDFs, links and images.
- [ ] Improved iPad support.
- [ ] Home screen widgets.
- [ ] iCloud synchronization through CloudKit.
- [ ] Additional customization and appearance options.

## Development Status

**Current stage:** Core application and data management development.

The application currently has a working foundation for course management, task creation, task organization, task status updates, and Pomodoro integration.

Development is ongoing, with the next focus being the completion and refinement of the remaining productivity features.

---

*Decluttering Study — Organize your studies, one task at a time.*
