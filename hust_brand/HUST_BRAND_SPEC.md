# Quy chuẩn nhận diện thương hiệu ĐHBK Hà Nội (HUST Brand Identity)

Trích xuất trực tiếp từ `hust_brand/hust-core.sty`, `hust_brand/beamercolorthemeHUST.sty`, `hust_brand/HUST_Beamer_Theme_README.md` và bộ tài nguyên chính thức trong `hust_brand/`.

## 1. Bảng màu chuẩn (HUST Color Palette)

| Vai trò | Tên màu | Mã Hex | Giá trị RGB | Ghi chú sử dụng |
|---|---|---|---|---|
| **Chính (Primary)** | HUST Crimson (Đỏ cờ) | `#CE1628` | `206, 22, 40` | Màu chủ đạo nhận diện thương hiệu ĐHBK Hà Nội (cover, nhấn mạnh, tiêu đề, badge) |
| **Chính (Primary)** | Vàng sao (Yellow) | `#F3C108` | `243, 193, 8` | Điểm nhấn nổi bật trên nền đỏ / navy |
| **Chính (Primary)** | Đen chữ (Charcoal Black) | `#231F20` | `35, 31, 32` | Chữ nội dung chính trên nền sáng |
| **Phụ (Secondary)** | HUST Navy (Xanh lam đậm) | `#003366` | `0, 51, 102` | Màu chủ đạo cho tông kỹ thuật / học thuật xanh lam, header hoặc cột đối sánh |
| **Phụ (Secondary)** | Đỏ thứ cấp | `#C02034` | `192, 32, 52` | Biến thể đỏ đậm hơn cho thanh tiêu đề hoặc gradient tinh tế |
| **Phụ (Secondary)** | Cam nhấn | `#F57F20` | `245, 127, 32` | Nhấn cảnh báo / biểu đồ |
| **Phụ (Secondary)** | Vàng phụ đề | `#FFDE59` | — | Phụ đề / highlight trên nền đỏ hoặc navy |
| **Nền & Viền** | Trắng / Xám | `#FFFFFF`, `#F7F8FA`, `#55585B`, `#A6A6A6` | — | Nền slide nội dung sáng sạch, đường phân cách chân trang |

## 2. Nhận diện văn bản & Khẩu hiệu

- **Tên đơn vị (Tiếng Việt):** `ĐẠI HỌC BÁCH KHOA HÀ NỘI`
- **Tên đơn vị (Tiếng Anh):** `HANOI UNIVERSITY OF SCIENCE AND TECHNOLOGY`
- **Khẩu hiệu (Slogan):** `ONE LOVE. ONE FUTURE.`
- **Phông chữ chuẩn:**
  - Tiêu đề: **Avant Garde** (*TeX Gyre Adventor* / sans-serif hình học hiện đại như Montserrat / Inter / Arial Bold)
  - Nội dung: **Lato**, **Arial** hoặc **Times New Roman** hỗ trợ đầy đủ tiếng Việt Unicode.

## 3. Tài nguyên đồ họa chính thức đi kèm

Thư mục `hust_brand/assets/` gồm 28 file PNG độ nét cao:
- `hust-shield.png` (`478x716`): Logo khiên Bách khoa đơn lập.
- `logo-full.png` (`2385x716`): Logo đầy đủ kèm chữ `ĐẠI HỌC BÁCH KHOA HÀ NỘI | HANOI UNIVERSITY OF SCIENCE AND TECHNOLOGY`.
- `footer-hust.png` (`803x160`), `footer-hust-white.png` (`803x160`), `footer-full.png` (`1946x314`), `footer-mark.png` (`209x314`), `footer-wordmark.png` (`803x314`): Bộ logo chân trang nền sáng & nền tối.
- `bg-cover-red-169.png`, `bg-cover-blue-169.png` (`2560x1440`): Họa tiết chấm tròn chuyển màu (*halftone ring pattern*) trang bìa chuẩn 16:9.
- `bg-dark-red-169.png`, `bg-dark-blue-169.png` (`2560x1440`): Nền tối cho slide bìa / chuyển mục / kết luận.
- `bg-panel-red-169.png`, `bg-panel-blue-169.png`, `bg-background-red-169.png`, `bg-background-blue-169.png`: Nền slide nội dung và panel 16:9.

Thư mục `hust_brand/references/`:
- `so_tay_huong_dan_nhan_dien_thuong_hieu_dhbk_ha_noi_pdf.pdf`: Sổ tay hướng dẫn nhận diện thương hiệu ĐHBK Hà Nội.
- `[HUST] - RED PPT TEMPLATE 2026 - 16x9.pptx`, `[HUST] - BLUE PPT TEMPLATE 2026 - 16x9.pptx` (và bản `4x3`): Mẫu PowerPoint 2026 chính thức.

## 4. Nguyên tắc trình bày slide chuẩn Bách khoa (tỉ lệ 16:9)

- **Slide bìa & slide kết luận**: Sử dụng cặp màu nhận diện **Đỏ HUST `#CE1628`** + trắng/đen `#231F20` (hoặc Navy `#003366`), kèm logo khiên/logo đầy đủ của ĐHBK Hà Nội, khẩu hiệu `ONE LOVE. ONE FUTURE.`, họa tiết vòng chấm halftone đặc trưng.
- **Slide nội dung**: Nền trắng sạch `#FFFFFF`, thanh tiêu đề gọn với điểm nhấn `#CE1628` / `#003366`, chân trang thống nhất (logo Bách khoa nhỏ bên trái, tên đề tài ở giữa, số trang `n / N` bên phải).
- **Mỗi slide một thông điệp rõ ràng**, kết hợp trực quan sơ đồ khối Simulink, biểu đồ kết quả `results/Fig*.png`, bảng thông số cô đọng và ảnh chụp mô phỏng thực tế.
