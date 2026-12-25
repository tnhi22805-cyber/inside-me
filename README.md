# Inside Me – Khám phá cơ thể

Game giáo dục 2D phong cách hoạt hình pastel được xây dựng bằng **Godot Engine 4.x (GDScript)**.

## Cách mở và chạy game

1. Cài đặt **Godot Engine 4.2+** (khuyến nghị Godot 4.3/4.4 bản Standard).
2. Mở Godot → chọn **Import** → trỏ tới file `project.godot` trong thư mục `e:\game\inside me`.
3. Nhấn **F5** (Play Project) để bắt đầu chơi!

> Tất cả hình ảnh 2D pastel (mô hình cơ thể + 20 cơ quan) và hiệu ứng âm thanh đều được tạo trực tiếp bằng code GDScript nên dự án chạy ngay, không lo thiếu file ảnh/âm thanh hay lỗi `.import`.

## Cấu trúc dự án

- `autoload/`
  - `game_data.gd`: Dữ liệu 5 khu vực, 20 cơ quan, 40 câu hỏi trắc nghiệm, manh mối thám tử, quá trình sinh học, cấp độ và 5 huy hiệu.
  - `save_manager.gd`: Lưu/tải tiến trình ngoại tuyến bằng JSON (`user://inside_me_save.json`).
  - `audio_manager.gd`: Bộ tạo hiệu ứng âm thanh hoạt hình bằng `AudioStreamWAV`.
  - `scene_router.gd`: Chuyển màn hình mượt mà và truyền ngữ cảnh.
- `components/`
  - `ui_theme.gd`: Hệ màu và style nút/thẻ pastel dùng chung.
  - `organ_icon.gd`: Bộ vẽ 2D pastel cho 20 cơ quan.
  - `body_model.gd`: Mô hình cơ thể người tương tác (tự động bổ sung cơ quan khi hoàn thành khu vực).
  - `top_bar.gd`: Thanh tiêu đề hiển thị điểm, cấp độ và nút bật/tắt âm thanh.
  - `organ_info_modal.gd`: Hộp thoại thông tin chi tiết cơ quan.
- `screens/`
  - `main_menu`: Màn hình chính
  - `world_map`: Bản đồ 5 khu vực
  - `body_explorer`: Khám phá cơ thể
  - `zone_hub`: Giới thiệu & điều phối thử thách từng khu vực
  - `organ_puzzle`: Ghép cơ quan (kéo thả chuột)
  - `organ_detective`: Thám tử cơ quan
  - `how_it_works`: Sắp xếp trình tự & nối bước sinh học
  - `quiz`: Trắc nghiệm (8 câu/khu vực hoặc tổng hợp 40 câu)
  - `result`: Kết quả, thưởng & xem trước cơ thể vừa hoàn thiện
  - `encyclopedia`: Bách khoa 20 cơ quan
  - `achievements`: 5 huy hiệu & cấp độ (Beginner → Master)
  - `settings`: Cài đặt tên người chơi, âm thanh & đặt lại tiến trình
