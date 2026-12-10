# Thông tin bộ slide trình bày (bản 10 slide)

- **Tên deck:** Điều khiển giữ đội hình nhiều UAV và tránh vật cản bằng Improved APF
- **Liên kết Artifact (riêng tư, chỉ chủ sở hữu mở được):** https://claude.ai/artifact/7eWs4X6cEeV7gwRRY3YSNT
- **Bản Google Slides (Google Trang trình bày):** https://docs.google.com/presentation/d/1m567SlCWOov2r-qSo0oEyKKlyCF-9PJ3NEK1bSHW_jk/edit
- **File PowerPoint (.pptx):** `slides/Dieu_khien_giu_doi_hinh_UAV_Improved_APF.pptx` (xuất từ Artifact qua Chia sẻ › Xuất › PowerPoint — Phông chữ hiện tại, `1.76 MB`).
- **Định dạng:** Artifact Slides / Google Slides (.pptx), 16:9, 10 trang, phong cách học thuật theo HUST Beamer: dải tiêu đề đỏ `#CE1628` (tiêu đề trắng, dòng mô tả vàng `#FFDE59`), nền trắng, khối giải thích viền trái vuông (đỏ `#CE1628` hoặc navy `#003366`), chân trang `footer-hust.png` + tên đề tài + `n / 10`. Tiêu đề Montserrat, nội dung Arial.
- **Mã nguồn deck (HTML/CSS từng slide):** `slides/deck_src/project/`
- **Ảnh cắt từ ảnh chụp màn hình** (bỏ thanh taskbar, cửa sổ nền): `slides/live_crop.png`, `slides/sim_crop.png`

## Cấu trúc 10 slide

| # | Id | Nội dung và cách giải thích | Hình dùng |
|---|---|---|---|
| 1 | cover | Bìa HUST: tên đề tài, trích dẫn Sheng H. et al., CJA 36(11), 2023, ĐHBK Hà Nội, ONE LOVE. ONE FUTURE. | logo-full, bg-cover-red-169 |
| 2 | overview | Đặc điểm UAV cánh cố định (R_min ≈ 216,2 m, bao bay pt 2); cấu trúc H∞ + Improved APF trong bài báo; các kịch bản Mục 5 (cập nhật trực tiếp trên Google Slides) | bg-panel-red-169-clean |
| 3 | architecture | Chữ V RD1/RD2; ý nghĩa vật lý 3 hàm truyền; bao bay pt (2); luồng tín hiệu Simulink | sim_crop |
| 4 | diagnosis | Vì sao KX0 gây cực `0,034 ± 1,05i`: bảng đơn vị gain, quy đổi chia cho T, T², 1, T; cực sau quy đổi; vì sao chỉ quy đổi KX | — |
| 5 | install | Ba bước cài đặt: điều kiện đầu hàm truyền, Integrator2 `E_i`, tag global và lệnh dốc | — |
| 6 | res51 | Diễn biến quá độ 5.1.1–5.1.4 và nguyên nhân cơ học của từng sai lệch | Fig17, Fig19, Fig22, Fig24 |
| 7 | apf | Vì sao APF cổ điển thất bại; ba cải tiến (dịch tâm d_s, véc-tơ thoát cực trị, mở góc ψ_c) | Fig27 |
| 8 | kalert | Mâu thuẫn K_alert: cự ly cảnh báo ≈ 308 m và ≈ 617 m; đọc đồ thị mode; bảng kiểm chứng | Fig28, Fig28_mode |
| 9 | res52 | Bumpless + anti-windup; Case 1 vs Case 2 (ngưỡng ≈ 563 m); kết quả 5.2.2 | Fig32, Fig33, live_crop |
| 10 | conclusion | Sản phẩm bàn giao, đóng góp, hướng phát triển, cảm ơn | bg-dark-red-169, footer-hust-white |

## Ghi chú nội dung

- Số liệu lấy từ `docs/BAO_CAO_KET_QUA.md`, `docs/GIA_DINH.md`, `docs/HUONG_DAN_CHO_AI.md`, `results/results_51.csv`, `results/results_52.csv`.
- Các số do tôi suy ra (không có sẵn trong tài liệu dự án), đã ghi chú trong speaker notes:
  - Cự ly cảnh báo ở 5.2.1: 0,75·(216,2 + 195) ≈ 308 m và 1,50·(216,2 + 195) ≈ 617 m (từ pt 42).
  - Ngưỡng tắt mode giữa hai vật cản ở 5.2.2: 1,25·(216,2 + 130) + 130 ≈ 563 m. Đây là lý do 600 m (Case 1) tắt được và 350 m (Case 2) thì không; tài liệu GIA_DINH.md cũng ghi mốc 563 m và 433 m này.
  - Hệ số quy đổi KX thực chất là chia cho T, T², 1, T (T = l/V0 ≈ 4,04 s); cực quy đổi theo giây ≈ −0,134 ± 0,455i (cực chuẩn hóa nhân V0/l).
  - Mốc thời gian ≈ 2 s, ≈ 10 s, ≈ 61 s ở slide 8 được đọc từ đồ thị `Fig28_mode.png`, chỉ mang tính xấp xỉ.
- Slide 6 dùng đồ thị khoảng cách tương đối x, y, z đại diện cho từng kịch bản; Fig16–26 còn lại được nhắc trong speaker notes.
- Hướng phát triển thứ 3 ở slide 10 (vật cản động, nhiều UAV hơn) là đề xuất mở rộng, chưa kiểm chứng.
- Chưa xem trước bản render (không có Playwright/Chromium trong môi trường này); nên mở deck kiểm tra bố cục các slide dày chữ (2, 4, 6, 8, 9).
