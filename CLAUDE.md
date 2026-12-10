# Workspace Dự Án: Điều khiển giữ đội hình nhiều UAV và tránh vật cản bằng APF cải tiến

Đây là thư mục tổng hợp toàn bộ tài nguyên của dự án tái tạo, hiệu chỉnh và mô phỏng trên **MATLAB R2022b / Simulink** theo bài báo khoa học:
> Sheng H. et al., *"New multi-UAV formation keeping method based on improved artificial potential field"*, *Chinese Journal of Aeronautics* 36(11), 2023, pp. 249–270 (`docs/main.pdf`).

## Cấu trúc thư mục
- `docs/`:
  - `main.pdf`: Bài báo khoa học gốc (22 trang).
  - `HUONG_DAN_CHO_AI.md`: Đặc tả kỹ thuật, phân tích lỗi mô hình gốc và tiêu chí nghiệm thu.
  - `Giai_thich_mo_hinh_Improved_APF.docx`: Phân tích hiện trạng mô hình ban đầu.
  - `GIA_DINH.md`: Giải trình toàn bộ thông số tự chọn và xử lý mâu thuẫn từ bài báo.
  - `BAO_CAO_KET_QUA.md`: Kết quả kiểm chứng định lượng đầy đủ (Mục 5.1, 5.2.1, 5.2.2).
  - `Improved_APF_review.html`: Trang tổng hợp đối chiếu mô hình ban đầu với bài báo.
- `original_models/`:
  - `Improved_APF_R2025a.slx`: Mô hình Simulink gốc lưu ở R2025a (chỉ có 1 Leader + 1 Follower, chưa có APF).
  - `Improved_APF_R2022b.slx`: Bản hạ phiên bản mở được trên MATLAB R2022b.
- `matlab_v2/`:
  - Phần 5.1: `params_51.m`, `build_51.m`, `run_51.m`, `Formation_51.slx`.
  - Phần 5.2.1: `APF_Guidance.m`, `params_521.m`, `apf_single.m`.
  - Phần 5.2.2: `params_52.m`, `build_52.m`, `run_52.m`, `Formation_APF_52.slx`.
  - Chạy tổng hợp & trực quan hóa: `run_all.m`, `play_visual_52.m`, `go52.m`.
- `results/`:
  - `Fig16.png`–`Fig26.png`: 4 kịch bản giữ đội hình 3 UAV (Mục 5.1.1–5.1.4).
  - `Fig27.png`, `Fig28.png`, `Fig28_mode.png`: 1 UAV tránh 3 vật cản với APF cải tiến & so sánh `K_alert = 0.75` vs `1.50` (Mục 5.2.1).
  - `Fig29.png`–`Fig33.png`: Đội hình 3 UAV giữ đội hình + tránh 3 vật cản, đối chiếu Case 1 (cách `600 m`) và Case 2 (cách `350 m`) (Mục 5.2.2).
  - `Simulink_Formation_APF_52_view.png`, `Live_Visual_Simulation_52.png`: Ảnh chụp sơ đồ Simulink `Formation_APF_52` và cửa sổ mô phỏng trực quan 2D/3D/Mode Switching (`t = 125.0 s`).
  - `results_51.csv`, `results_52.csv`, `summary_521.mat`: Số liệu định lượng đã kiểm chứng.
- `hust_brand/`:
  - `HUST_BRAND_SPEC.md`: Tổng hợp quy chuẩn màu sắc, phông chữ, logo, bố cục nhận diện **Đại học Bách khoa Hà Nội (HUST)**.
  - `assets/`: 28 tài nguyên đồ họa (logo khiên, logo đầy đủ, footer, background cover/panel 16:9 & 4:3).
  - `references/`: Sổ tay nhận diện thương hiệu ĐHBK Hà Nội PDF + 4 mẫu PowerPoint 2026 chính thức (Red & Blue, 16:9 & 4:3).
- `slides/`: Thư mục đích lưu file trình chiếu / ghi chú đầu ra (nếu xuất cục bộ).

## Điểm kỹ thuật cốt lõi đã phát hiện & giải quyết
1. **Lỗi mất ổn định kênh X ở mô hình gốc**: Ma trận `KX0 = [3.98 -1.57 -0.23 -0.79]` của bài báo được thiết kế trên mô hình **không thứ nguyên**; dùng trực tiếp cho tín hiệu vật lý tạo cặp cực dương `0.034 ± 1.05i` gây phân kỳ `V` (`-380..540 m/s`). Giải pháp: quy đổi `KX = V0 * KX0 .* [1/l, 1/(l*T), 1/V0, 1/(V0*T)] = [0.98500, -0.096160, -0.23, -0.19552]` (`l = 100*sqrt(2)`, `T = l/V0`), giữ nguyên `KY`, `KZ`.
2. **Khởi động không giật (Bumpless Start) & Bao bay pt (2)**: Dùng `Transfer Fcn (with initial outputs)` khởi tạo `V0 = 35 m/s`, `h0 = 200 m`, kết hợp điều kiện đầu `Integrator2` (`E_i`), `Rate Limiter` (`h_rate_max ≈ 9.38 m/s`, `psi_rate_max ≈ 0.1618 rad/s`, `a_max = 5 m/s^2`, `V in [20, 70] m/s`) và chuyển Tag `Goto5/Goto6` sang `global` cho cả 2 Follower (`y_c = ±100 m`, `x_c = 100 m`).
3. **Mâu thuẫn hệ số cảnh báo `K_alert` & Thoát cực trị địa phương**: Bảng 5 ghi `K_alert = 0.75` nhưng pt (43) đòi hỏi `K_alert > 1`; mô phỏng chứng minh `0.75` va chạm vật cản 1 (`minDist = 135.59 m < R_obs = 150 m`), còn `1.50` an toàn (`192.32 m`). Thêm nhiễu ngang `0.05` khi `|sin(psi)| < 1e-3` giúp thoát cực trị địa phương khi lực đẩy ngược trục X.
4. **Chuyển mạch mượt (Bumpless Switching + Anti-windup) ở Mục 5.2.2**: Từng UAV tự chuyển chế độ `mode ∈ {0: H∞ Formation, 1: APF Avoidance}` qua `Unit Delay` (`Ts = 0.02 s`), giữ bộ tích phân `H∞` bám trạng thái cân bằng khi `mode = 1` để tránh xoay `±360°` khi quay về đội hình; đạt khoảng cách cặp UAV tối thiểu `29.77–30.04 m > 20 m`, sai số cuối `1e-9..3.9e-7 m`.

## Lưu ý khi tạo Slide bằng Artifact Slides trong Claude
- Dùng **Artifact tool** với loại **Slides** (`type_url: "https://claude.ai/artifact/8jTsAFQMFDb2oA8MsPJ2eL"`) để tạo bộ slide trình chiếu ~9 trang theo đúng quy chuẩn nhận diện thương hiệu Đại học Bách khoa Hà Nội (`hust_brand/HUST_BRAND_SPEC.md`, màu chủ đạo Đỏ HUST `#CE1628`, nhấn Vàng `#F3C108` / Navy `#003366`, logo & slogan ĐHBK Hà Nội).
- Tận dụng các số liệu định lượng chính xác từ `docs/BAO_CAO_KET_QUA.md`, `results/results_51.csv`, `results/results_52.csv` và nhúng/tham chiếu hình ảnh thực tế trong `results/` cùng tài nguyên thương hiệu trong `hust_brand/assets/`.
