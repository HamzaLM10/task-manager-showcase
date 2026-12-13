# Hamza App

**English** | [العربية](#arabic)

A task and team management mobile app for company managers, built with Flutter using Clean Architecture. It covers projects, tasks, team roles, announcements, employee requests, documents, reports and audit logs, in Arabic and English.

> The backend is not included, and the API URL in this repository is a placeholder. Signing in requires a compatible REST API.

## Features and screens

### Authentication and security

- Company registration with OTP verification by email or WhatsApp
- Login by email with automatic token refresh
- Password recovery in three steps
- Biometric login and progressive lockout after failed attempts

| Login | Registration | OTP verification |
|:---:|:---:|:---:|
| <img src="docs/screenshots/login.png" width="240" alt="Login"> | <img src="docs/screenshots/register.png" width="240" alt="Registration"> | <img src="docs/screenshots/verify_code.png" width="240" alt="OTP verification"> |

| Password recovery |
|:---:|
| <img src="docs/screenshots/forgot_password.png" width="240" alt="Password recovery"> |

### Dashboard and navigation

- Statistics for employees, projects and overdue tasks
- Completion rate, upcoming tasks and status breakdowns that open filtered lists
- Bottom navigation with a quick add button

| Home | Quick add | More |
|:---:|:---:|:---:|
| <img src="docs/screenshots/home.png" width="240" alt="Home"> | <img src="docs/screenshots/quick_add.png" width="240" alt="Quick add"> | <img src="docs/screenshots/more.png" width="240" alt="More"> |

### Projects

- Search, status chips and priority and date filters
- Details with progress, tasks, comments and media tabs
- Create and edit with live preview, schedule, team and attachments
- In-app viewer for images, video and PDF

| Projects | Project details | Project form |
|:---:|:---:|:---:|
| <img src="docs/screenshots/projects.png" width="240" alt="Projects"> | <img src="docs/screenshots/project_details.png" width="240" alt="Project details"> | <img src="docs/screenshots/project_form.png" width="240" alt="Project form"> |

| Media | Comments |
|:---:|:---:|
| <img src="docs/screenshots/project_media.png" width="240" alt="Media"> | <img src="docs/screenshots/comments.png" width="240" alt="Comments"> |

### Tasks

- Standalone tasks and project tasks
- Per-assignee progress and overdue badges
- Create, edit and delete with attachments
- Comments with replies, reactions and attachments

| Tasks | Task details | Task form |
|:---:|:---:|:---:|
| <img src="docs/screenshots/tasks.png" width="240" alt="Tasks"> | <img src="docs/screenshots/task_details.png" width="240" alt="Task details"> | <img src="docs/screenshots/task_form.png" width="240" alt="Task form"> |

### Team, roles and permissions

- Members with search, filters, activation and job positions
- Invitations by email or WhatsApp with position and role
- Role hierarchy as a tree
- Grouped permissions with automatic dependencies and member assignment

| Members | Positions | Invitation |
|:---:|:---:|:---:|
| <img src="docs/screenshots/team.png" width="240" alt="Members"> | <img src="docs/screenshots/positions.png" width="240" alt="Positions"> | <img src="docs/screenshots/invite.png" width="240" alt="Invitation"> |

| Roles tree | Role details | Role form |
|:---:|:---:|:---:|
| <img src="docs/screenshots/roles.png" width="240" alt="Roles tree"> | <img src="docs/screenshots/role_details.png" width="240" alt="Role details"> | <img src="docs/screenshots/role_form.png" width="240" alt="Role form"> |

### Announcements, requests and notifications

- Announcements to all or selected employees with read tracking
- Employee requests: approve, reject with a reason and assign
- In-app notifications with read and unread filters

| Announcements | Announcement details | Employee requests |
|:---:|:---:|:---:|
| <img src="docs/screenshots/announcements.png" width="240" alt="Announcements"> | <img src="docs/screenshots/announcement_details.png" width="240" alt="Announcement details"> | <img src="docs/screenshots/requests.png" width="240" alt="Employee requests"> |

| Request details | Notifications |
|:---:|:---:|
| <img src="docs/screenshots/request_details.png" width="240" alt="Request details"> | <img src="docs/screenshots/notifications.png" width="240" alt="Notifications"> |

### Documents and archive

- Share files with all or selected employees
- Electronic archive with custom categories
- Expiry dates and status, filtering and sorting
- Trash with restore, file replacement and download

| Shared files | Upload document | Archive |
|:---:|:---:|:---:|
| <img src="docs/screenshots/shared_files.png" width="240" alt="Shared files"> | <img src="docs/screenshots/shared_upload.png" width="240" alt="Upload document"> | <img src="docs/screenshots/archive.png" width="240" alt="Archive"> |

| Document details | Add document | Trash |
|:---:|:---:|:---:|
| <img src="docs/screenshots/archive_details.png" width="240" alt="Document details"> | <img src="docs/screenshots/archive_form.png" width="240" alt="Add document"> | <img src="docs/screenshots/archive_trash.png" width="240" alt="Trash"> |

### Reports and audit logs

- Review employee work reports and comment on them
- Audit log with filters and before and after values

| Work reports | Report details | Audit logs |
|:---:|:---:|:---:|
| <img src="docs/screenshots/work_reports.png" width="240" alt="Work reports"> | <img src="docs/screenshots/report_details.png" width="240" alt="Report details"> | <img src="docs/screenshots/audit_logs.png" width="240" alt="Audit logs"> |

| Change details |
|:---:|
| <img src="docs/screenshots/audit_details.png" width="240" alt="Change details"> |

### Themes and languages

- Arabic (RTL) and English (LTR)
- Light, dark and system themes
- Offline caching for the main lists

| Dark mode | Arabic | Language picker |
|:---:|:---:|:---:|
| <img src="docs/screenshots/dark_mode.png" width="240" alt="Dark mode"> | <img src="docs/screenshots/arabic.png" width="240" alt="Arabic"> | <img src="docs/screenshots/language.png" width="240" alt="Language picker"> |

## Tech stack

| Area | Tools |
|---|---|
| State management | flutter_bloc (Bloc and Cubit) |
| Architecture | Clean Architecture, get_it |
| Navigation | go_router |
| Networking | Dio with automatic token refresh |
| Local storage | Drift (SQLite), flutter_secure_storage, shared_preferences |
| Security | local_auth |
| Localization | Flutter gen-l10n |

## Project structure

```text
lib/
  app/        router
  core/       network, database, theme, shared widgets
  features/   one folder per feature: data, domain, presentation
  l10n/       Arabic and English strings
```

## Getting started

```bash
flutter pub get
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs
flutter run
```

---

<a id="arabic"></a>

<div dir="rtl">

## العربية

تطبيق موبايل لإدارة المهام والفريق، موجّه لمدراء الشركات ومبني بـ Flutter وفق Clean Architecture. يغطي المشاريع والمهام والأدوار والتعاميم وطلبات الموظفين والملفات والتقارير وسجل التدقيق، بالعربية والإنجليزية.

> الـ back end غير مرفق، ورابط الـ API في هذا المستودع رابط وهمي. يتطلب تسجيل الدخول REST API متوافقاً.

### المصادقة والأمان

- تسجيل شركة برمز تحقق عبر البريد أو واتساب
- تسجيل الدخول مع تجديد تلقائي للجلسة
- استعادة كلمة المرور في ثلاث خطوات
- الدخول بالبصمة وقفل تدريجي بعد المحاولات الفاشلة

### الرئيسية والتنقل

- إحصائيات الموظفين والمشاريع والمهام المتأخرة
- نسبة الإنجاز والمهام القادمة وتوزيع الحالات مع فتح القوائم مفلترة
- شريط تنقل سفلي مع زر إضافة سريعة

### المشاريع

- بحث وشرائح حالة وفلترة بالأولوية والتاريخ
- تفاصيل بتبويبات للإنجاز والمهام والتعليقات والوسائط
- إنشاء وتعديل مع معاينة حيّة وجدول زمني وفريق ومرفقات
- عارض داخلي للصور والفيديو وPDF

### المهام

- مهام مستقلة ومهام داخل المشاريع
- تقدم كل مسؤول وشارة التأخر
- إنشاء وتعديل وحذف مع المرفقات
- تعليقات مع ردود وتفاعلات ومرفقات

### الفريق والأدوار والصلاحيات

- الأعضاء مع البحث والفلترة والتفعيل والمسميات الوظيفية
- دعوات بالبريد أو واتساب مع المسمى والدور
- أدوار هرمية على شكل شجرة
- صلاحيات مجمّعة مع تطبيق التبعيات تلقائياً وتعيين الأعضاء

### التعاميم والطلبات والإشعارات

- تعاميم لكل الموظفين أو لمحددين مع متابعة القراءة
- طلبات الموظفين: موافقة ورفض مع السبب وإسناد
- إشعارات داخل التطبيق مع فلترة المقروء وغير المقروء

### الملفات والأرشيف

- مشاركة الملفات مع كل الموظفين أو محددين
- أرشيف إلكتروني بتصنيفات خاصة
- تواريخ انتهاء وحالات مع فلترة وترتيب
- سلة محذوفات مع استعادة، واستبدال الملف وتنزيله

### التقارير وسجل التدقيق

- مراجعة تقارير عمل الموظفين والتعليق عليها
- سجل تدقيق مع فلترة وعرض القيم قبل التغيير وبعده

### المظهر واللغة

- العربية (RTL) والإنجليزية (LTR)
- وضع فاتح وداكن وحسب النظام
- حفظ القوائم الرئيسية لعرضها دون اتصال

</div>
