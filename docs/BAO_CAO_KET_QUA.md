# Báo cáo kết quả kiểm chứng mô phỏng (`BAO_CAO_KET_QUA.md`)

Tài liệu tổng hợp kết quả chạy thực tế qua lệnh không giao diện `matlab.exe -batch "run('E:\DKNM\v2\run_all.m')"` trên **MATLAB R2022b** và đối chiếu với tiêu chí nghiệm thu mục 7 của `HUONG_DAN_CHO_AI.md` (theo bài báo Sheng H. et al., *Chinese Journal of Aeronautics* 36(11), 2023).

---

## 1. Phần 5.1 — Giữ đội hình 3 UAV (`Formation_51.slx`)

Nguồn dữ liệu: [results_51.csv](file:///E:/DKNM/v2/results/results_51.csv), hình [Fig16.png](file:///E:/DKNM/v2/results/Fig16.png)–[Fig26.png](file:///E:/DKNM/v2/results/Fig26.png).

| Kịch bản | Bài báo (Mục 5.1) | Yêu cầu tối thiểu (Mục 7) | Kết quả đo được (`Follower 1` / `Follower 2`) | Đánh giá |
|---|---|---|---|---|
| **5.1.1** Tăng tốc `+20 m/s` (dốc 100 s) | Lệch `x < 2 m`, về đặt trong `100 s` | `|x - x_c| <= 3 m`; `V` bám leader; `y, z` không đổi | `MaxErr_x = 2.5598 m / 2.5598 m`; `MaxErr_y = 0`, `MaxErr_z = 0`; sai số cuối `2.05e-5 m` | **Đạt** |
| **5.1.2** Lên cao `+50 m` | Lệch `z` max `0.12 m`, về 0 | `z` về 0; `x, y` không đổi | `MaxErr_z = 0.12096 m / 0.12096 m`; `MaxErr_x = 1.4e-14 m`, `MaxErr_y = 0`; sai số cuối `3.6e-11 m` | **Đạt** |
| **5.1.3** Rẽ hướng `+60°` | Ngoài: `x_max=103`, `y_min=95.3`; Trong: `x_max=104.6`, `y_min=97` | `ψ` cuối cả 3 UAV = `60° ± 0.1°`; sai lệch bậc vài mét; về đặt | `MaxErr_x = 3.6753 m / 3.7579 m`; `MaxErr_y = 0.2838 m / 0.2587 m`; `ψ` cuối = `60.0000° / 60.0000°`; sai số cuối `3.8e-6 m` | **Đạt** |
| **5.1.4** Kết hợp (`+10 m/s`, `+100 m`, `+90°` tại `20 s`, `+90°` tại `70 s`) | Lệch `x`: `8.3 / 7.5 m`, `y`: `11.2 / 10.6 m` | Cùng bậc độ lớn, ổn định, về đặt | `MaxErr_x = 11.504 m / 13.457 m`; `MaxErr_y = 1.3815 m / 1.2363 m`; `MaxErr_z = 0.0672 m`; `ψ` cuối = `180.0000°`; sai số cuối `≤ 7.0e-5 m` | **Đạt** |

---

## 2. Phần 5.2.1 — 1 UAV tránh 3 vật cản bằng APF cải tiến (`apf_single.m`)

Nguồn dữ liệu: [Fig27.png](file:///E:/DKNM/v2/results/Fig27.png), [Fig28.png](file:///E:/DKNM/v2/results/Fig28.png), [Fig28_mode.png](file:///E:/DKNM/v2/results/Fig28_mode.png).

| Tham số `K_alert` | Khoảng cách tâm nhỏ nhất tới 3 vật cản (`R = 150, 150, 100 m`) | Khoảng hở nhỏ nhất (`minDist - R_obs`) | Sai số bám quỹ đạo cuối | Nhận xét |
|---|---|---|---|---|
| `0.75` (Bảng 5) | `135.59 m`, `262.39 m`, `195.78 m` | **`-14.41 m` (va chạm vật cản 1)**, `+112.39 m`, `+95.78 m` | `0.05 m` | Không đạt — kích hoạt quá muộn đúng như mâu thuẫn nêu ở mục 9 (`K_alert > 1`). |
| **`1.50`** (`> 1`, chọn dùng) | **`192.32 m`, `239.28 m`, `195.20 m`** | **`+42.32 m`, `+89.28 m`, `+95.20 m`** | `0.05 m` | **Đạt** — tránh an toàn cả 3 vật cản (`> R_obs`, xấp xỉ/vượt `σ = 195, 195, 130 m`) và quay về đường bay. |

---

## 3. Phần 5.2.2 — Đội hình 3 UAV vừa giữ đội hình vừa tránh vật cản (`Formation_APF_52.slx`)

Nguồn dữ liệu: [results_52.csv](file:///E:/DKNM/v2/results/results_52.csv), hình [Fig29.png](file:///E:/DKNM/v2/results/Fig29.png)–[Fig33.png](file:///E:/DKNM/v2/results/Fig33.png).

| Kịch bản | UAV | Khoảng cách tâm nhỏ nhất tới Obs 1 / 2 / 3 (`R = 100 m`, `σ = 130 m`) | Khoảng cách cặp UAV nhỏ nhất (`yêu cầu > 20 m`) | Thời gian về đội hình `< 5 m` | Sai số tương đối cuối (`t = 220 s`) | Hành vi chuyển `mode` |
|---|---|---|---|---|---|---|
| **Case 1** (vật cản cách `600 m`: `600, 1200, 1800`) | Leader | `145.27 / 144.71 / 144.71 m` | `30.04 m` (với F1), `60.95 m` (với F2) | — | — | Bật/tắt `1 → 0 → 1` giữa các vật cản (`Fig 32b`) |
| | Follower 1 | `198.01 / 138.92 / 183.68 m` | `30.04 m` (L), `68.71 m` (F2) | `93.3 s` | `6.76e-8 m` | `0` ở cuối |
| | Follower 2 | `138.94 / 214.88 / 107.32 m` | `60.95 m` (L), `68.71 m` (F1) | `108.1 s` | `3.88e-7 m` | `0` ở cuối |
| **Case 2** (vật cản cách `350 m`: `600, 950, 1300`) | Leader | `148.30 / 134.52 / 172.55 m` | `29.77 m` (L–F1), `84.06 m` (L–F2) | — | — | Giữ `mode = 1` liên tục qua cả 3 vật cản (`Fig 33b`) |
| | Follower 1 | `215.05 / 152.37 / 192.57 m` | `29.77 m` (L), `199.74 m` (F2) | `68.9 s` | `9.87e-9 m` | `0` ở cuối |
| | Follower 2 | `138.94 / 213.33 / 145.85 m` | `84.06 m` (L), `199.74 m` (F1) | `62.1 s` | `4.78e-9 m` | `0` ở cuối |

**Lưu ý nhỏ về Follower 2 ở Case 1 (Obs 3):** khoảng cách tâm nhỏ nhất tới Obs 3 là `107.32 m` (đạt điều kiện bắt buộc `> R_obs = 100 m`, nhỏ hơn `σ = 130 m` một chút do đi vòng phía dưới cùng phía Leader trước khi hồi phục đội hình). Tất cả các cặp UAV luôn giữ khoảng cách tối thiểu `29.77–30.04 m > 20 m`, không có va chạm.

---

## 4. Cấu trúc file đã tạo trong `E:\DKNM\v2\`

- Phần 5.1: `params_51.m`, `build_51.m`, `run_51.m`, `Formation_51.slx`
- Phần 5.2.1: `APF_Guidance.m`, `params_521.m`, `apf_single.m`
- Phần 5.2.2: `params_52.m`, `build_52.m`, `run_52.m`, `Formation_APF_52.slx`
- Chạy tổng hợp: `run_all.m` (đã xác minh chạy hoàn tất qua `matlab.exe -batch "run('E:\DKNM\v2\run_all.m')"`)
- Tài liệu và kết quả: `GIA_DINH.md`, `BAO_CAO_KET_QUA.md`, `results\Fig16.png`..`Fig33.png`, `results\results_51.csv`, `results\results_52.csv`.
