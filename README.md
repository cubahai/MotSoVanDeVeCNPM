# Mini Jira

Mini Jira là ứng dụng Flutter quản lý công việc theo dự án, lấy cảm hứng từ Jira/Trello. Ứng dụng hỗ trợ tạo dự án, theo dõi công việc qua bảng Kanban, xem danh sách, thống kê tiến độ và trao đổi trực tiếp trong từng công việc.

## Tính năng đã triển khai

### Xác thực người dùng
- Đăng nhập bằng email và mật khẩu thông qua Firebase Authentication.
- Đăng ký tài khoản mới kèm họ tên và địa chỉ.
- Lưu thông tin hồ sơ người dùng vào Firestore.
- Tự động chuyển đổi giữa màn hình đăng nhập và trang làm việc dựa trên trạng thái đăng nhập.
- Đăng xuất khỏi ứng dụng.
- Hiển thị thông báo lỗi xác thực bằng tiếng Việt.

### Quản lý dự án
- Tạo dự án với tên và mô tả.
- Lọc dự án theo người dùng sở hữu.
- Chuyển đổi nhanh giữa các dự án trong thanh bên.
- Hiển thị trạng thái dự án trống khi tài khoản chưa có dự án.

### Quản lý công việc
- Tạo công việc mới với tiêu đề, mô tả, trạng thái, mức ưu tiên, người phụ trách và hạn hoàn thành.
- Chỉnh sửa, cập nhật trạng thái và xóa công việc.
- Phân loại công việc thành ba trạng thái: Cần làm, Đang làm và Hoàn thành.
- Phân loại mức ưu tiên: Cao, Trung bình và Thấp.
- Tìm kiếm công việc theo tiêu đề hoặc mô tả.
- Lọc công việc theo mức độ ưu tiên.
- Tính phần trăm tiến độ dự án dựa trên số công việc ở trạng thái Hoàn thành.

### Bảng Kanban
- Hiển thị công việc theo ba cột: Cần làm, Đang làm và Hoàn thành.
- Kéo thả thẻ công việc giữa các cột để cập nhật trạng thái thời gian thực.
- Thêm công việc nhanh với trạng thái mặc định của từng cột.
- Mở chi tiết công việc khi nhấn vào thẻ.

### Danh sách công việc
- Hiển thị công việc dạng bảng với trạng thái, mức ưu tiên và người phụ trách.
- Hỗ trợ truy cập nhanh các thao tác sửa và xóa.
- Hiển thị thông báo phù hợp khi danh sách trống hoặc không khớp bộ lọc.

### Chi tiết và bình luận
- Hiển thị đầy đủ thông tin, mô tả, người phụ trách và hạn hoàn thành của công việc.
- Thay đổi trạng thái trực tiếp trong cửa sổ chi tiết.
- Gửi và theo dõi bình luận theo thời gian thực.
- Xác nhận trước khi xóa công việc.

### Dashboard thống kê
- Hiển thị tổng số công việc.
- Thống kê số công việc theo trạng thái.
- Thống kê phân bổ công việc theo mức độ ưu tiên.
- Hiển thị tỷ lệ bằng thanh tiến độ.

### Giao diện
- Thiết kế giao diện Material 3 với bảng màu xanh hiện đại.
- Bo tròn, bóng nhẹ và các trạng thái hover/drag phù hợp.
- Tối ưu bố cục cho màn hình rộng.
- Hiển thị trạng thái loading, danh sách trống và lỗi xác thực.

## Công nghệ và kiến trúc

- Flutter/Dart
- Firebase Core
- Firebase Authentication
- Cloud Firestore
- Material 3
- Intl

Cấu trúc thư mục hiện tại:

```text
lib/
├── core/theme/                     # Theme chung của ứng dụng
├── data/datasources/remote/        # Firebase Auth và Firestore services
├── features/
│   ├── auth/                       # Mô hình luồng đăng nhập/đăng ký
│   ├── projects/                   # Mô hình và giao diện dự án
│   └── tasks/                      # Mô hình, ViewModel-style logic và các màn hình công việc
├── shared/widgets/                 # Dialog tạo/sửa công việc và chi tiết công việc
├── firebase_options.dart           # Cấu hình Firebase theo nền tảng
└── main.dart                       # Khởi tạo Firebase và điều hướng theo auth state
```

Dữ liệu Firestore được tổ chức theo cấu trúc:

```text
users/{uid}
projects/{projectId}
  └── tasks/{taskId}
      └── comments/{commentId}
```

## Yêu cầu môi trường

- Flutter SDK tương thích Dart SDK `^3.13.4`
- Tài khoản Firebase
- Firebase Authentication được bật
- Cloud Firestore Database đã được tạo
- FlutterFire CLI nếu cần cấu hình lại Firebase cho nền tảng khác

## Cài đặt và chạy dự án

1. Cài các package:

```bash
flutter pub get
```

2. Cấu hình Firebase cho dự án:

```bash
flutterfire configure
```

3. Chạy ứng dụng:

```bash
flutter run
```

Để kiểm tra phân tích mã nguồn:

```bash
flutter analyze
```

Để chạy test:

```bash
flutter test
```
