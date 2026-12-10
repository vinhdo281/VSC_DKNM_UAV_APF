# Tài liệu giải trình các thông số tự chọn và giả định (`GIA_DINH.md`)

Tài liệu này ghi nhận toàn bộ các thông số bài báo không nêu rõ hoặc có mâu thuẫn mà mô hình `E:\DKNM\v2\` phải tự chọn/xử lý khi tái tạo kết quả trên **MATLAB R2022b**.

---

## 1. Quy đổi bộ điều khiển kênh X và mô hình đầu vào (Mục 3 / 5.1)

| Hạng mục | Giá trị đã chọn | Lý do và căn cứ |
|---|---|---|
| Ma trận `KX` | `V0 * [3.98 -1.57 -0.23 -0.79] .* [1/l, 1/(l*T), 1/V0, 1/(V0*T)]` = `[0.98500, -0.096160, -0.23, -0.19552]` (`l = 100*sqrt(2)`, `T = l/V0`) | `KX` gốc của bài báo thiết kế cho mô hình không thứ nguyên; dùng trực tiếp cho tín hiệu có thứ nguyên làm hệ mất ổn định (`0.034 ± 1.05i`). Chỉ quy đổi `KX`, giữ nguyên `KY`, `KZ` theo kiểm chứng mục 2A. |
| Bộ khởi động không giật (`E1`, `E2`) | `E_i = [-(KX(1)*x0 + KX(3)*V0)/KX(2); -(KY(1)*y0)/KY(2); 0; 0; 0]` | Triệt tiêu xung lệnh tại `t = 0` khi ghép `Transfer Fcn (with initial outputs)` có `Y0 = U0 = V0 / 0 / h0`. |
| Thời điểm bắt đầu cơ động (`5.1.2–5.1.4`) | `t = 20 s` (và lần rẽ thứ hai ở `5.1.4` tại `t = 70 s`) | Bài báo không nêu rõ thời điểm bắt đầu ở `5.1.2–5.1.3` (chỉ nêu `20 s` và `70 s` ở `5.1.4`), lấy thống nhất `t = 20 s`. |
| Dạng tín hiệu cơ động (`5.1.2–5.1.4`) | Dạng dốc (ramp): `5.1.2` dốc `+50 m` trong `12.5 s` (`4 m/s`); `5.1.3` dốc `+60°` trong `90 s`; `5.1.4` dốc trong `45 s` cho mỗi pha (`20 s` và `70 s`) | Vì các hàm truyền lái tự động của follower có thêm `Rate Limiter` theo pt (2) (`±9.38 m/s`, `±0.1618 rad/s`), lệnh bậc thang tức thì gây bão hòa tốc độ bên trong vòng kín `H∞` và cuộn tích phân. Chọn lệnh dốc trơn nằm trong bao bay pt (2) (khớp hình 18, 21, 23 bài báo về thời gian quá độ). |

---

## 2. Giới hạn bao bay phương trình (2)

Bài báo đưa ra pt (2) nhưng không công bố trị số cụ thể:

| Tham số | Giá trị đã chọn | Lý do |
|---|---|---|
| Góc nghiêng tối đa `phi_max` | `30°` (`pi/6 rad`) | Giá trị chuẩn cho UAV cánh cố định tầm trung; cho bán kính lượn tối thiểu `R_min = V^2/(g·tan(30°)) ≈ 216.2 m` ở `V = 35 m/s`, và tốc độ quay tối đa `psi_rate_max = g·tan(30°)/V0 ≈ 0.1618 rad/s`. |
| Góc bổ nhào/ngóc tối đa `theta_max` | `15°` (`pi/12 rad`) | Cho tốc độ thay đổi độ cao tối đa `h_rate_max = V0·tan(15°) ≈ 9.38 m/s`. |
| Vận tốc `[Vmin, Vmax]` | `[20, 70] m/s` | Đối xứng quanh tốc độ hành trình `V0 = 35..55 m/s`, tránh stall (`< 20 m/s`) và quá tốc (`> 70 m/s`). |
| Gia tốc dọc tối đa `a_max` | `5 m/s²` | Đủ lớn để bám lệnh tăng tốc `5.1.1` (`0.2 m/s²`) và bù tốc độ khi quay vòng. |
| Vị trí đặt `Rate_Psi` ở `5.2.2` | Giữ ở `Lead Mod`, bỏ bão hòa tốc độ `Rate_Psi` nội vòng `F1 Mod` (thay bằng bão hòa góc `Sat_Hinf_Psi = ±0.65 rad`) | Kênh Y của `H∞` có hệ số `-400·ψ_W - 100·ψ̇_W`; nếu chèn `Rate Limiter` `±0.1618 rad/s` nối tiếp ngay trước hàm truyền follower khi chuyển mạch từ APF về `H∞` sẽ làm trễ pha lớn gây dao động quay vòng. Giới hạn biên độ `±0.65 rad` kết hợp anti-windup giữ phản hồi trơn và không quay vòng. |

---

## 3. Tham số thuật toán APF cải tiến (Mục 4, 5.2.1 và 5.2.2)

| Tham số | Giá trị đã chọn | Lý do / xử lý mâu thuẫn |
|---|---|---|
| Khoảng dịch gốc `d_s` (pt 38) | `0.5 * R_min` (`< R_min`) | Thỏa mãn điều kiện `d_s < R_min` sau pt (39), tạo vùng biến dạng đủ sớm trước vật cản. |
| Góc lệch quỹ đạo tối đa `xi_max` (pt 41) | `pi / 3` (`60°`) | Nằm trong `(0, pi/2)`, đủ nhanh để kéo UAV trở lại đường bay sau khi tránh vật cản mà không cắt góc vuông quá gắt. |
| Bán kính chuẩn hóa quỹ đạo `R_obj` (pt 41) | `100 m` | Cùng bậc với bán kính vật cản `R_obs = 100..150 m` và cự ly đội hình `100 m`. |
| Bán kính ảnh hưởng tối đa `sigma_max` (pt 44) | `max(1.3 * R_obs)` (`195 m` ở `5.2.1`, `130 m` ở `5.2.2`) | Chuẩn hóa hệ số `K_Fl / sigma_max` theo đúng vật cản lớn nhất trong kịch bản. |
| Hệ số cảnh báo `K_alert` (Bảng 5 vs pt 43) | **5.2.1**: `1.50` (có chạy so sánh với `0.75`); **5.2.2**: `1.25` | Bảng 5 ghi `0.75` nhưng lời văn sau pt (43) yêu cầu `K_alert > 1`. Thử nghiệm trực tiếp `5.2.1` chứng minh `0.75` làm UAV chạm vào vật cản 1 (`minDist = 135.59 m < 150 m`), còn `1.50` tránh an toàn (`192.32 m`). Ở `5.2.2`, chọn `1.25` (`> 1`) để khoảng cách kích hoạt `1.25*(216.2+130)+130 ≈ 563 m < 600 m` giúp `Case 1` tắt về `mode = 0` giữa hai vật cản như Hình 32(b). |
| Thoát cực trị địa phương (pt 47) | `a = 0.8, b = 1.2` + nhiễu ngang `0.05` khi `|sin(psi)| < 1e-3` | Tránh trường hợp lực đẩy hướng thẳng ngược vận tốc dọc trục X (`sin(0) = 0`) khiến `[a*cos(0), b*sin(0)]` vẫn bằng 0 theo trục Y. |

---

## 4. Phối hợp đội hình – tránh vật cản ở `5.2.2`

| Hạng mục | Lựa chọn | Lý do |
|---|---|---|
| Chế độ chuyển mạch `mode` | Mỗi UAV tự tính `mode` theo pt (42)–(43) qua `Unit Delay` (`Ts = 0.02 s`) | Khớp trực tiếp đồ thị 3 xung lệch pha của Leader, Follower 1, Follower 2 trong Hình 32(b) bài báo và đạt đầy đủ tiêu chí an toàn/hồi phục đội hình. |
| Tọa độ vật cản `Case 2` | `[600, 50, 100; 950, -50, 100; 1300, 50, 100]` | Bài báo không cho tọa độ `Case 2`. Rút khoảng cách theo trục X từ `600 m` (`Case 1`) xuống `350 m` để trước khi ra khỏi vùng `sigma` của vật cản trước (`+130 m`) UAV đã đi vào vùng `K_alert*(R_min + sigma)` của vật cản sau (`433 m`), giữ `mode = 1` liên tục giống Hình 33(b). |
| Chống bão hòa và chuyển mạch mượt (Bumpless + Anti-windup) | Khi `mode = 1`, `e_y_int` và `e_psi_int` bám theo trạng thái cân bằng (`0.002*Y`, `4.01*psi_W + psidot_W`); khi `mode = 0`, anti-windup trơn trên cả kênh X (`[-15, +35]`) và kênh Y (`0.65*tanh(dpsi/0.65)`) | Ngăn hiện tượng đóng băng tích phân lớn trước khi tránh vật cản gây xoay `±360°` lúc bật lại `H∞`, đồng thời đảm bảo giải `ode45` liên tục không kẹt bước nhỏ. |
| Thời gian mô phỏng `5.2.2` | `220 s` | Đủ dài để quan sát cả quá trình vượt 3 vật cản lẫn thời điểm 2 follower hồi phục hoàn toàn về sai lệch `< 5 m` (`62–108 s`) và tiến tới `0.000 m`. |
