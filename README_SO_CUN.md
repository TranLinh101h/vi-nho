# Ví Nhỏ

**Ví Nhỏ: Sổ Quản Lý Chi Tiêu** dành cho Android 7.0 trở lên. Tên dưới biểu tượng là **Ví Nhỏ** khi Android dùng tiếng Việt và **TinyWallet** với ngôn ngữ mặc định và mã ứng dụng là `com.tlmobile.socun`.

Ghi chi tiêu, quét hóa đơn, xem lịch âm, tổng kết, nhắc nhở, sao lưu và tiện ích đều chạy trên thiết bị. Các tính năng miễn phí, không cần tài khoản và không có quảng cáo. Chỉ luồng ủng hộ thật cần kết nối với Google Play.

## Chạy và kiểm thử Android

Cài Flutter stable, Android SDK Platform 36 và NDK 28.2.13676358. Sau đó chạy trong thư mục dự án.

```sh
flutter pub get
dart run build_runner build
flutter gen-l10n
flutter analyze
flutter test
flutter build apk --debug
flutter run
```

APK debug nằm ở `build/app/outputs/flutter-apk/app-debug.apk`. Nếu thay hình icon hoặc splash, chạy `dart run flutter_launcher_icons` và `dart run flutter_native_splash:create` để tạo lại tài nguyên Android. Ứng dụng đóng gói sẵn font Be Vietnam Pro, ảnh Corgi từ bộ Stitch và mô hình nhận dạng Latin của ML Kit.

## Cài đặt ví

Mở biểu tượng bánh răng trên thanh trên cùng để đổi tên sổ, chọn một trong 12 con giáp và đổi ngôn ngữ. Tên mặc định theo ngôn ngữ của ứng dụng khi để trống. Tên, màu và ngôn ngữ cũng cập nhật trên tiện ích Android. Schema Drift v2 thêm ba tùy chọn và giữ dữ liệu cũ. Bản sao lưu JSON cũ vẫn có thể khôi phục.

## Kiểm tra quét hóa đơn

1. Bật chế độ máy bay và tắt Wi-Fi. Mở **Lịch → Quét hóa đơn**.
2. Chọn **Chụp hóa đơn** hoặc **Thư viện**. Dùng hóa đơn in rõ có dòng như `Tổng thanh toán: 65.000 ₫` và ngày `05/12/2026`.
3. Kiểm tra ảnh thu nhỏ, tổng số tiền, ngày và danh mục gợi ý. Sửa các ô nếu cần rồi bấm **Lưu khoản chi**.
4. Chọn đúng ngày in trên hóa đơn trong lịch. Mở khoản chi, phóng to ảnh trong chi tiết và thử **Chỉnh sửa** hoặc **Xóa khoản chi**.

Parser được kiểm bằng các trường đã chú thích của [11 hóa đơn MC-OCR 2021](https://github.com/ndcuong91/MC_OCR/blob/master/mc_ocr/data/mcocr_train_df.csv) và các tình huống bổ sung như tổng bị tách dòng, tiền viết tắt, mã hóa đơn và tiền thối.

## Ghim tiện ích trên Android

1. Trên màn hình chính Android, nhấn giữ vùng trống, chọn **Tiện ích** hoặc **Widgets**, tìm **Ví Nhỏ** rồi kéo tiện ích **4 × 2** ra màn hình. Có thể dùng **Cài đặt → Ghim tiện ích** trên launcher hỗ trợ.
2. Bấm **+ Ghi ngay** hoặc **+**. Ví Nhỏ sẽ mở thẳng hộp **Thêm khoản chi**, kể cả khi app đã đóng.
3. Ghi khoản chi cho hôm nay rồi về màn hình chính. Tiện ích sẽ hiển thị tổng chi, hạn mức và thanh tiến độ. Thử đổi hạn mức, sửa hoặc xóa khoản chi để kiểm tra cập nhật.
4. Tiện ích lên lịch cập nhật lúc sang ngày mới và đến giờ nhắc đã chọn (mặc định 19:00). Khi Android chỉ cho phép lịch gần đúng, Doze và launcher có thể làm chậm lần cập nhật.

## Kiểm tra nhắc nhở và sao lưu

- Cho phép thông báo của Ví Nhỏ trong Android. Trong **Cài đặt**, chỉnh giờ nhắc ghi chi tiêu thành vài phút tới để thử. Khi chưa có quyền báo thức chính xác, Ví Nhỏ dùng lịch gần đúng của Android.
- Trong **Nhắc nhở**, tạo nhắc một lần hoặc lặp hằng tuần, tháng, năm. Lịch lặp ngày 31 và 29/02 bỏ qua tháng hoặc năm thiếu ngày đó. Các lịch đặc biệt được tính trước cho bốn năm và được gia hạn khi mở app.
- **Cài đặt → Sao lưu** tạo tệp JSON kèm ảnh hóa đơn. Chọn vị trí trên thiết bị để giữ bản sao cục bộ. **Khôi phục** thay thế dữ liệu trong app sau khi xác nhận. Giới hạn một tệp là 128 MB và mỗi ảnh là 20 MB.

## Chuẩn bị đưa lên Google Play

Giữ mã ứng dụng `com.tlmobile.socun` trong Play Console khi phát hành bản `1.1.1+4`. Cập nhật tên cửa hàng theo ngôn ngữ.

- Tiếng Việt **Ví Nhỏ: Sổ Quản Lý Chi Tiêu**
- Tiếng Anh **TinyWallet: Cute Expense Log**

Kiểm tra trạng thái của ba [sản phẩm mua một lần](https://support.google.com/googleplay/android-developer/answer/1153481?hl=vi).

| Mã sản phẩm | Mức ủng hộ tại Việt Nam |
| --- | ---: |
| `tip_coffee` | 25.000 ₫ |
| `tip_pate` | 59.000 ₫ |
| `tip_big_pack` | 129.000 ₫ |

Trong APK debug, `kEnableMockTip = true` cho phép bấm thử nhiều lần để thấy hộp thoại cảm ơn và huy hiệu trái tim. Bản release gọi Google Play Billing, lấy giá do cửa hàng trả về và xử lý lượt ủng hộ dạng consumable.

Dùng keystore tải lên của bạn và tạo `android/key.properties` với các trường `storeFile`, `storePassword`, `keyAlias`, `keyPassword`. `storeFile` là đường dẫn tuyệt đối hoặc tương đối tính từ thư mục `android`. Tệp cấu hình và keystore đã được loại khỏi Git.

```sh
flutter build appbundle --release
```

Tải AAB đã ký lên kênh kiểm thử nội bộ, cài từ Google Play bằng tài khoản kiểm thử và thử mua lặp lại từng sản phẩm trước khi phát hành. Giao dịch thật cần cấu hình và tài khoản thử trong Play Console.
