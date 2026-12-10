# VSC_DKNM_UAV_APF — Dự án Giữ Đội Hình Đa UAV & Tránh Vật Cản (Improved APF)

Workspace VS Code tập hợp đầy đủ mã nguồn MATLAB/Simulink R2022b, tài liệu đối chiếu bài báo khoa học, kết quả mô phỏng kiểm chứng và bộ nhận diện thương hiệu **Đại học Bách khoa Hà Nội (HUST)**.

## Thư mục chính
- [docs/BAO_CAO_KET_QUA.md](docs/BAO_CAO_KET_QUA.md) — Bảng đối chiếu kết quả 5.1, 5.2.1, 5.2.2
- [docs/GIA_DINH.md](docs/GIA_DINH.md) — Giải trình tham số tự chọn & xử lý mâu thuẫn bài báo
- [docs/HUONG_DAN_CHO_AI.md](docs/HUONG_DAN_CHO_AI.md) — Đặc tả kỹ thuật toàn dự án
- Bài báo gốc (không kèm file PDF trong repo): Sheng H. et al., *New multi-UAV formation keeping method based on improved artificial potential field*, *Chinese Journal of Aeronautics* 36(11), 2023, pp. 249–270
- `matlab_v2/` — Toàn bộ script `.m` và mô hình `Formation_51.slx`, `Formation_APF_52.slx`
- `original_models/` — Bản sao mô hình gốc R2025a và R2022b
- `results/` — Biểu đồ `Fig16.png`–`Fig33.png`, ảnh mô phỏng trực quan và CSV kết quả
- [hust_brand/HUST_BRAND_SPEC.md](hust_brand/HUST_BRAND_SPEC.md) — Bộ nhận diện ĐHBK Hà Nội (chỉ kèm `assets/`)
- `slides/` — Nơi lưu sản phẩm / outline bài trình bày dự án

## Lưu ý
- Mô hình chạy trên **MATLAB R2022b / Simulink**; chạy toàn bộ bằng `matlab_v2/run_all.m`.
- Một số đường dẫn trong tài liệu (`E:\DKNM\v2\`) là đường dẫn máy gốc; thay bằng thư mục `matlab_v2/` khi chạy lại.
- Logo, họa tiết trong `hust_brand/assets/` là tài sản thương hiệu của Đại học Bách khoa Hà Nội, chỉ dùng cho mục đích học thuật; không kèm sổ tay và mẫu PowerPoint chính thức của trường.
- Bài báo gốc thuộc bản quyền của tác giả và nhà xuất bản; repo này chỉ chứa phần tái tạo, hiệu chỉnh và mô phỏng.
