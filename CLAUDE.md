# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a single-page HTML school management application (منارة التعليم الذكي - Smart Education Lighthouse) built with vanilla HTML, CSS, and JavaScript. It uses Font Awesome via CDN for icons.

## Running the Project

Open `ayman.html` directly in any modern web browser. No build process or server required.

## Code Structure

The entire application is contained in a single file:
- **ayman.html**: Contains all HTML, CSS, and JavaScript for admin, teacher, and student roles

### Key Sections in ayman.html
- **Login System**: Role-based login (admin, teacher, student, parent) with show/hide sections
- **Admin Dashboard**: Full school management (students, teachers, classes, schedule, grades, attendance, files, notifications)
- **Teacher Dashboard**: Class management (assignments, grades, attendance, weekly schedule, messaging, notifications)
- **Student Dashboard**: Personal dashboard (subjects, weekly schedule, homework, todos, notifications)

### Section IDs
- `#loginSection` - Login page
- `#adminSection` - Admin dashboard (hidden by default)
- `#teacherSection` - Teacher dashboard (hidden by default)
- `#studentSection` - Student dashboard (hidden by default)

### Prefix Conventions
- Teacher modals: `teacher-` prefix (e.g., `teacherWeekModal`, `.teacher-week-modal`)
- Student modals: `student-` prefix (e.g., `studentProfileModal`, `.student-profile-modal`)
- Teacher JS variables: `teacher` prefix (e.g., `teacherStudents`, `teacherAssignments`)
- Student JS variables: `student` prefix (e.g., `studentSubjects`, `studentTodos`)

### JavaScript Functions by Category
- **Authentication**: `handleLogin()`, `logout()`, `showRole()`
- **Admin**: `renderDashboard()`, `showAdminPage()`, teacher/student CRUD modals
- **Teacher**: `showTeacherWeekModal()`, `showTeacherSettingsModal()`, grading/attendance functions
- **Student**: `studentRenderSubjects()`, `studentRenderWeekTable()`, todo/homework functions

## Merge Operation

The file was created by merging three separate files (ayman.html, teacher.html, student.html) into one. All modal IDs, CSS classes, and JS variables were renamed with role-specific prefixes to avoid conflicts.

## Testing

No automated tests exist for this project. Manual testing via browser is sufficient.
