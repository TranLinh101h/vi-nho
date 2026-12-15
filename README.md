# Ví Nhỏ · TinyWallet

![Ví Nhỏ](store-listing/vi-VN/feature_graphic_1024x500.png)

Ứng dụng Flutter ghi chi tiêu **offline** cho Android (7.0+). Không cần tài khoản, không quảng cáo, dữ liệu nằm hoàn toàn trên thiết bị.

## Hình minh hoạ

| Cún biểu cảm | Quét hóa đơn | Tổng kết | Nhắc nhở | Không quảng cáo |
| :---: | :---: | :---: | :---: | :---: |
| <img src="store-listing/vi-VN/screenshots/01-cun-bieu-cam.png" width="160"> | <img src="store-listing/vi-VN/screenshots/02-quet-hoa-don.png" width="160"> | <img src="store-listing/vi-VN/screenshots/03-tong-ket.png" width="160"> | <img src="store-listing/vi-VN/screenshots/04-nhac-nho.png" width="160"> | <img src="store-listing/vi-VN/screenshots/05-khong-quang-cao.png" width="160"> |

## Tính năng

- Ghi chi tiêu theo lịch (có lịch âm), hạn mức ngày và danh mục.
- Quét hóa đơn offline bằng ML Kit Text Recognition, tự nhận tổng tiền, ngày và gợi ý danh mục.
- Tổng kết theo tuần/tháng, mascot Corgi đổi biểu cảm theo mức chi tiêu.
- Nhắc ghi chi tiêu hằng ngày và nhắc ngày đặc biệt (lặp tuần/tháng/năm).
- Tiện ích màn hình chính 4×2 với nút **+ Ghi ngay**.
- Sao lưu/khôi phục JSON kèm ảnh hóa đơn.
- Chọn 12 con giáp làm theme, hỗ trợ tiếng Việt và tiếng Anh.
- Ủng hộ nhà phát triển qua Google Play Billing (mua một lần, consumable).

## Công nghệ

Flutter · Dart · Riverpod · go_router · Drift (SQLite) · Google ML Kit · in_app_purchase · home_widget · flutter_local_notifications

```
lib/
├── app/        # App shell, theme, design tokens
├── core/       # Data layer (Drift), format, categories
├── features/   # calendar, expenses, receipts, summary, reminders, settings, tips, widget, mascot
└── l10n/       # ARB + generated localizations
```

## Chạy dự án

Yêu cầu: Flutter stable, Android SDK Platform 36, NDK 28.2.13676358.

```sh
flutter pub get
dart run build_runner build
flutter gen-l10n
flutter analyze
flutter test
flutter run
```

## Build release

Keystore và mật khẩu **không** nằm trong repo. Tạo `android/key.properties` cục bộ:

```properties
storeFile=/duong/dan/toi/upload-keystore.jks
storePassword=...
keyAlias=...
keyPassword=...
```

```sh
flutter build appbundle --release
```

Hướng dẫn chi tiết (kiểm thử OCR, widget, nhắc nhở, cấu hình Google Play): [README_SO_CUN.md](README_SO_CUN.md).

## Thư mục thiết kế

- `stitch_thi_t_k_ui_ux_s_c_n/`, `new_ui/`: mockup UI/UX.
- `store-listing/`: ảnh đăng Google Play.
- `docs/privacy-policy.html`: chính sách quyền riêng tư.
