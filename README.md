# Mini Jira

Mini Jira là ứng dụng quản lý công việc theo dự án, được xây dựng bằng Flutter và Firebase. Dự án giúp người dùng tổ chức công việc theo workspace, dự án, bảng Kanban, danh sách công việc, bình luận và dashboard thống kê.

Ứng dụng hiện chủ yếu hỗ trợ chạy trên Web, đồng thời có thể mở rộng cho các nền tảng được Flutter hỗ trợ.

## Mục lục

- [Tính năng chính](#tính-năng-chính)
- [Kiến trúc ứng dụng](#kiến-trúc-ứng-dụng)
- [Cấu trúc thư mục](#cấu-trúc-thư-mục)
- [Luồng hoạt động](#luồng-hoạt-động)
- [Mô hình dữ liệu Firestore](#mô-hình-dữ-liệu-firestore)
- [Công nghệ sử dụng](#công-nghệ-sử-dụng)
- [Yêu cầu môi trường](#yêu-cầu-môi-trường)
- [Cài đặt và chạy dự án](#cài-đặt-và-chạy-dự-án)
- [Cấu hình Firebase](#cấu-hình-firebase)
- [Kiểm thử](#kiểm-thử)
- [Các trạng thái dữ liệu](#các-trạng-thái-dữ-liệu)
- [Hướng phát triển](#hướng-phát-triển)

## Tính năng chính

### Xác thực người dùng

- Đăng nhập bằng email và mật khẩu.
- Đăng ký tài khoản với email, mật khẩu, họ tên và địa chỉ.
- Chuẩn hóa email về chữ thường trước khi lưu và tra cứu.
- Lưu hồ sơ người dùng vào collection `users` trong Cloud Firestore.
- Theo dõi trạng thái đăng nhập bằng Firebase Authentication stream.
- Tự động chuyển người dùng đến trang đăng nhập hoặc màn hình làm việc.
- Đăng xuất tài khoản.
- Hiển thị thông báo xác thực bằng tiếng Việt.

Các trường hợp xác thực thường gặp được xử lý như: email không hợp lệ, tài khoản không tồn tại, mật khẩu sai, email đã được sử dụng, mật khẩu yếu và lỗi xác thực không xác định.

### Quản lý workspace

- Tạo workspace mới với tên do người dùng nhập.
- Xác định người tạo workspace làm chủ workspace.
- Lưu danh sách UID thành viên và danh sách email thành viên.
- Chuyển đổi workspace bằng dropdown trong thanh bên trái.
- Chỉ hiển thị workspace có chứa UID của người dùng đang đăng nhập.
- Hiển thị danh sách thành viên của workspace.
- Cho phép chủ workspace mời tài khoản đã đăng ký bằng email.
- Cho phép chủ workspace xóa thành viên khỏi workspace.
- Không cho xóa chủ workspace khỏi workspace.
- Tự động chuẩn hóa email thành viên khi thêm hoặc xóa.
- Tự động chuyển các dự án cũ chưa có `workspaceId` sang workspace cá nhân của người dùng.

### Quản lý dự án

- Tạo dự án trong workspace đang được chọn.
- Lưu tên, mô tả, người tạo và workspace của dự án.
- Xem danh sách dự án theo workspace thời gian thực.
- Chọn dự án trong thanh sidebar.
- Chuyển workspace sẽ làm mới dự án và công việc đang hiển thị.
- Hiển thị trạng thái trống khi workspace chưa có dự án.

### Quản lý công việc

- Tạo công việc với:
  - Tiêu đề;
  - Mô tả;
  - Trạng thái;
  - Mức ưu tiên;
  - Người phụ trách;
  - Hạn hoàn thành.
- Chỉnh sửa toàn bộ thông tin công việc.
- Cập nhật trạng thái công việc.
- Xóa công việc với xác nhận.
- Tìm kiếm công việc theo tiêu đề hoặc mô tả.
- Lọc công việc theo mức ưu tiên.
- Hiển thị người phụ trách từ danh sách thành viên workspace.
- Vẫn giữ dữ liệu người phụ trách cũ nếu công việc không thuộc danh sách thành viên hiện tại.
- Tính tiến độ dự án dựa trên tỉ lệ công việc ở trạng thái `DONE`.

### Bảng Kanban

- Hiển thị công việc thành ba cột:
  - `TODO`: Cần làm;
  - `IN_PROGRESS`: Đang thực hiện;
  - `DONE`: Hoàn thành.
- Kéo thả thẻ công việc giữa các cột để thay đổi trạng thái.
- Cập nhật trạng thái trên Firestore khi thả thẻ.
- Thêm công việc nhanh với trạng thái tương ứng của cột.
- Mở chi tiết công việc bằng cách nhấn vào thẻ.

### Danh sách công việc

- Hiển thị công việc dạng bảng.
- Cung cấp thông tin tiêu đề, trạng thái, mức ưu tiên, người phụ trách và hạn hoàn thành.
- Hỗ trợ tìm kiếm và lọc theo mức ưu tiên.
- Cung cấp thao tác sửa và xóa nhanh.
- Hiển thị trạng thái trống khi chưa có công việc hoặc khi không có kết quả tìm kiếm.

### Chi tiết công việc và bình luận

- Mở một drawer/panel chi tiết công việc.
- Xem tiêu đề, mô tả, trạng thái, mức ưu tiên, người phụ trách và hạn hoàn thành.
- Cập nhật trạng thái công việc trực tiếp.
- Gửi bình luận có nội dung và email tác giả.
- Lắng nghe bình luận theo thời gian thực.
- Sắp xếp bình luận theo thời gian tạo tăng dần.
- Xác nhận trước khi xóa công việc.

### Dashboard thống kê

- Tổng số công việc trong dự án.
- Số công việc theo từng trạng thái.
- Số công việc theo mức ưu tiên.
- Phân bổ công việc theo người phụ trách trong workspace.
- Hiển thị người chưa được giao công việc.
- Hiển thị phần trăm cho từng người phụ trách.
- Hiển thị thanh tiến độ trong header dự án.

### Giao diện

- Material 3 với `AppTheme.light`.
- Tông màu chủ đạo xanh dương.
- Bố cục thanh bên, header dự án và vùng nội dung.
- Sidebar workspace và dự án.
- Các thẻ, bảng, dialog và container có bo góc.
- Trạng thái loading, dữ liệu trống, snackbar và thông báo lỗi.
- Bố cục thích nghi cho màn hình rộng và màn hình nhỏ ở màn đăng nhập.

## Kiến trúc ứng dụng

Dự án sử dụng phong cách phân lớp đơn giản:

```text
UI / Views
    ↓
Models
    ↓
Remote Data Sources / Services
    ↓
Firebase Authentication + Cloud Firestore
```

### Tầng View

- Màn hình và widget thuộc các thư mục `features/*/views`.
- Widgets quản lý trạng thái local bằng `StatefulWidget`.
- Dữ liệu Firebase realtime được nhận bằng `StreamBuilder`.
- Các cuộc thay đổi dữ liệu được gửi qua service classes.

### Tầng Model

- `WorkspaceModel`
- `ProjectModel`
- `TaskModel`
- `CommentModel`

Các model chịu trách nhiệm:

- Đọc dữ liệu từ `DocumentSnapshot`;
- Chuyển dữ liệu Firestore thành đối tượng Dart;
- Chuyển đối tượng thành `Map<String, dynamic>` khi ghi dữ liệu.

### Tầng Data Source

- `AuthService`: đăng nhập, đăng ký, đăng xuất và theo dõi trạng thái xác thực.
- `WorkspaceService`: workspace, thành viên và migration dự án cũ.
- `KanbanService`: dự án, công việc và bình luận.

## Cấu trúc thư mục

```text
lib/
├── core/
│   └── theme/
│       └── app_theme.dart             # Theme Material 3 dùng chung
├── data/
│   └── datasources/
│       └── remote/
│           ├── auth_service.dart      # Firebase Authentication
│           ├── workspace_service.dart # Workspace và thành viên
│           └── kanban_service.dart    # Dự án, công việc và bình luận
├── features/
│   ├── auth/
│   │   └── views/
│   │       └── login_screen.dart     # Đăng nhập và đăng ký
│   ├── projects/
│   │   ├── models/
│   │   │   └── project_model.dart
│   │   └── views/
│   │       └── project_sidebar_view.dart
│   ├── workspaces/
│   │   ├── models/
│   │   │   └── workspace_model.dart
│   │   └── views/
│   │       └── workspace_dialogs.dart
│   └── tasks/
│       ├── models/
│       │   ├── task_model.dart
│       │   └── comment_model.dart
│       └── views/
│           ├── home_screen.dart       # Workspace, dự án và điều hướng
│           ├── kanban_board_view.dart # Bảng Kanban kéo thả
│           ├── task_list_view.dart    # Chế độ danh sách
│           └── dashboard_view.dart    # Dashboard thống kê
├── shared/
│   └── widgets/
│       ├── task_dialog.dart           # Tạo/sửa công việc
│       └── task_detail_drawer.dart    # Chi tiết và bình luận
├── firebase_options.dart              # Cấu hình Firebase theo nền tảng
└── main.dart                          # Khởi tạo app và điều hướng auth

test/
├── widget_test.dart                   # Test khởi chạy ứng dụng
└── workspace_dashboard_test.dart      # Test dashboard và dropdown workspace

web/                                    # Kết quả cấu hình Flutter Web
firebase.json                           # Cấu hình hosting Firebase
pubspec.yaml                            # Dependencies và phiên bản ứng dụng
analysis_options.yaml                   # Quy tắc phân tích Dart/Flutter
```

## Luồng hoạt động

### Khởi tạo ứng dụng

1. `main()` khởi tạo Flutter binding.
2. Firebase được khởi tạo bằng `DefaultFirebaseOptions.currentPlatform`.
3. `MiniJiraApp` theo dõi trạng thái đăng nhập.
4. Nếu chưa đăng nhập, ứng dụng hiển thị `LoginScreen`.
5. Nếu đã đăng nhập, ứng dụng chuyển sang `HomeScreen`.

### Luồng workspace và dự án

1. `HomeScreen` lấy UID người dùng hiện tại.
2. `WorkspaceService` lắng nghe workspace có `memberIds` chứa UID đó.
3. Workspace đầu tiên được chọn nếu chưa có workspace trong state.
4. `KanbanService` lắng nghe dự án có `workspaceId` trùng workspace đang chọn.
5. Dự án đầu tiên được chọn nếu chưa có dự án trong state.
6. `KanbanService` lắng nghe công việc trong subcollection `tasks` của dự án.
7. Công việc được đưa vào Kanban, danh sách hoặc dashboard tùy chế độ xem.

### Luồng tạo workspace

1. Người dùng mở dialog tạo workspace.
2. Tên workspace được kiểm tra không để trống.
3. `WorkspaceService.createWorkspace()` ghi workspace mới.
4. UID và email người tạo được lưu vào `memberIds` và `memberEmails`.
5. `HomeScreen` chọn workspace vừa tạo.

### Luồng thêm thành viên

1. Chủ workspace nhập email.
2. Email được trim và chuyển về chữ thường.
3. `WorkspaceService` tra cứu tài khoản trong collection `users`.
4. Nếu tìm thấy, UID tài khoản được thêm vào `memberIds`.
5. Email được thêm vào `memberEmails` bằng `FieldValue.arrayUnion`.

### Luồng tạo và cập nhật công việc

1. Người dùng mở `TaskDialog`.
2. Thông tin công việc được kiểm tra.
3. `TaskModel` được tạo hoặc cập nhật.
4. `KanbanService` ghi dữ liệu vào:
   `projects/{projectId}/tasks/{taskId}`.
5. `StreamBuilder` nhận thay đổi và cập nhật giao diện.

### Luồng bình luận

1. Người dùng mở chi tiết công việc.
2. `WorkspaceService/KanbanService` không cần xác thực trực tiếp trong UI.
3. `KanbanService.getCommentsStream()` lắng nghe subcollection `comments`.
4. Khi gửi bình luận, dữ liệu được ghi kèm email tác giả và `createdAt`.

## Mô hình dữ liệu Firestore

### Collection `users`

```text
users/{uid}
├── uid: String
├── email: String
├── fullName: String
├── address: String
└── createdAt: Timestamp
```

### Collection `workspaces`

```text
workspaces/{workspaceId}
├── name: String
├── ownerId: String
├── memberIds: Array<String>
├── memberEmails: Array<String>
├── description: String?          # Mô hình hỗ trợ trường mở rộng
└── createdAt: Timestamp
```

### Collection `projects`

```text
projects/{projectId}
├── name: String
├── description: String
├── ownerId: String
├── workspaceId: String
└── createdAt: Timestamp
```

### Subcollection công việc

```text
projects/{projectId}/tasks/{taskId}
├── title: String
├── description: String
├── status: "TODO" | "IN_PROGRESS" | "DONE"
├── priority: "HIGH" | "MEDIUM" | "LOW"
├── assigneeEmail: String
├── dueDate: Timestamp
└── createdAt: Timestamp
```

### Subcollection bình luận

```text
projects/{projectId}/tasks/{taskId}/comments/{commentId}
├── content: String
├── authorEmail: String
└── createdAt: Timestamp
```

### Quan hệ dữ liệu

```text
User
  └── UID thuộc một hoặc nhiều Workspace
Workspace
  ├── nhiều Project
  └── danh sách memberIds/memberEmails
Project
  └── nhiều Task
Task
  └── nhiều Comment
```

## Công nghệ sử dụng

| Thành phần | Công nghệ |
| --- | --- |
| Framework UI | Flutter |
| Ngôn ngữ | Dart |
| Xác thực | Firebase Authentication |
| Cơ sở dữ liệu | Cloud Firestore |
| Giao diện | Material 3 |
| Định dạng ngày giờ | package `intl` |
| Kiểm thử widget | `flutter_test` |
| Phân tích mã nguồn | Flutter Analyzer và `flutter_lints` |

Các dependency chính trong `pubspec.yaml`:

- `firebase_core`
- `firebase_auth`
- `cloud_firestore`
- `intl`
- `cupertino_icons`
- `flutter_lints`

## Yêu cầu môi trường

- Flutter SDK tương thích Dart `^3.13.4`.
- Một project Firebase.
- Firebase Authentication với phương thức Email/Password.
- Cloud Firestore đã được tạo.
- Quyền truy cập Firebase cho nền tảng chạy ứng dụng.
- Trình duyệt Chrome nếu chạy bản Web.
- FlutterFire CLI nếu cần tạo lại `firebase_options.dart`.

Kiểm tra môi trường bằng:

```bash
flutter doctor
flutter --version
dart --version
```

## Cài đặt và chạy dự án

### 1. Cài dependencies

```bash
flutter pub get
```

### 2. Chạy trên Web

```bash
flutter run -d chrome
```

Hoặc chạy bằng cấu hình hosting hiện có:

```bash
flutter build web
firebase deploy --only hosting
```

### 3. Chạy trên nền tảng desktop/mobile

Windows:

```bash
flutter run -d windows
```

Android hoặc iOS cần cấu hình Firebase tương ứng trước khi chạy.

## Cấu hình Firebase

Cấu hình Web hiện tại nằm trong `lib/firebase_options.dart` và được sử dụng từ `main.dart`:

```dart
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

Nếu muốn cấu hình lại Firebase cho project khác:

```bash
dart pub global activate flutterfire_cli
flutterfire configure --project=<firebase-project-id>
```

Sau đó cập nhật Firebase Authentication và Firestore theo dự án mới.

### Authentication

Trong Firebase Console:

1. Mở **Authentication**.
2. Chọn **Sign-in method**.
3. Bật **Email/Password**.

### Firestore

Trong Firebase Console:

1. Mở **Firestore Database**.
2. Tạo database.
3. Cấu hình Security Rules phù hợp với quyền truy cập workspace và thành viên.

Ví dụ dữ liệu ban đầu cần có:

- Tài khoản đăng ký sẽ tạo document trong collection `users`.
- Workspace mới sẽ tạo document trong collection `workspaces`.
- Dự án mới sẽ tạo document trong collection `projects`.

## Kiểm thử

Chạy toàn bộ test:

```bash
flutter test
```

Chạy test workspace/dashboard:

```bash
flutter test test/workspace_dashboard_test.dart
```

Chạy phân tích mã nguồn:

```bash
flutter analyze
```

Các test hiện tại bao gồm:

- Widget test ứng dụng.
- Test dashboard phân bổ công việc theo thành viên.
- Test dropdown workspace không lỗi khi workspace đang chọn không có trong dữ liệu stream.

## Các trạng thái dữ liệu

### Trạng thái công việc

| Giá trị | Tên hiển thị | Màu mặc định |
| --- | --- | --- |
| `TODO` | Cần làm | Xám |
| `IN_PROGRESS` | Đang thực hiện | Xanh dương |
| `DONE` | Hoàn thành | Xanh lá |

### Mức ưu tiên

| Giá trị | Tên hiển thị |
| --- | --- |
| `HIGH` | Cao |
| `MEDIUM` | Trung bình |
| `LOW` | Thấp |

### Chế độ xem

- `0`: Kanban Board.
- `1`: Task List.
- `2`: Dashboard.

## Hướng phát triển

Các khả năng có thể bổ sung tiếp:

- Firestore Security Rules chi tiết theo workspace.
- Cập nhật và hiển thị vai trò thành viên.
- Xóa workspace và xóa dự án.
- Phân quyền chủ workspace và thành viên thường.
- Lịch, thông báo hạn công việc và deadline.
- Đính kèm tệp vào công việc.
- Hoạt động/nhật ký thay đổi công việc.
- Tìm kiếm workspace và dự án.
- Avatar và thông tin hồ sơ người dùng.
- Responsive layout cho màn hình nhỏ.
- Unit test và widget test cho toàn bộ service/dialog.
- Sắp xếp và phân trang dữ liệu Firestore.
