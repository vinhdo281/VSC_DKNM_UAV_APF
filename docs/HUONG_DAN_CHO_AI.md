# Nhiệm vụ: hoàn thiện mô hình Improved_APF trong MATLAB/Simulink để tái tạo kết quả bài báo

Tài liệu này dành cho một AI/agent khác thực hiện. Mọi thông tin cần thiết đều ở đây; bài báo gốc là `E:\DKNM\main.pdf` để tra khi cần.

**Bài báo:** Sheng H. và cộng sự, *New multi-UAV formation keeping method based on improved artificial potential field*, Chinese Journal of Aeronautics 36(11), 2023, tr. 249–270.

**Mục tiêu cuối:** có mô hình và script chạy được trên MATLAB R2022b, cho ra kết quả mô phỏng tương đương mục 5 của bài báo:
- **5.1** giữ đội hình 3 UAV (1 leader, 2 follower) với 4 kịch bản cơ động (Hình 16–26).
- **5.2.1** 1 UAV tránh 3 vật cản bằng APF cải tiến (Hình 27–28).
- **5.2.2** đội hình 3 UAV vừa giữ đội hình vừa tránh vật cản, kèm so sánh chuyển chế độ Case 1/Case 2 (Hình 29–33).

---

## 0. Môi trường và quy tắc làm việc

| Mục | Giá trị |
|---|---|
| MATLAB | R2022b, `D:\MATLAB\R2022b\bin\matlab.exe` (máy chỉ có bản này) |
| Toolbox có sẵn | Simulink, Stateflow, Control System, Robust Control (LMI: `mincx`), Report Generator, Simulink Extras |
| Thư mục làm việc | `E:\DKNM` |
| Bài báo | `E:\DKNM\main.pdf` (22 trang, trang 1 = tr. 249) |
| Mô hình gốc | `E:\DKNM\Improved_APF.slx`: lưu bằng R2025a, R2022b **không mở được**. **Không sửa.** |
| Mô hình R2022b | `E:\DKNM\R2022b\Improved_APF.slx`: bản đã hạ phiên bản, mở và biên dịch được. **Không sửa, chỉ copy.** |
| Tài liệu tham khảo | `E:\DKNM\Giai_thich_mo_hinh_Improved_APF.docx` (giải thích mô hình hiện tại) |

**Quy tắc:**
1. Không ghi đè file gốc. Tạo file mới trong `E:\DKNM\v2\` (mô hình, script, kết quả).
2. Mọi sửa đổi mô hình làm bằng **script MATLAB** (`build_*.m`) dùng API `load_system / add_block / add_line / set_param / replace_block / save_system`, để chạy lại được. Không chỉ sửa tay.
3. Chạy không giao diện: `matlab.exe -batch "run('E:\DKNM\v2\run_all.m')"`.
4. Trước `replace_block`/`add_block` từ thư viện, phải `load_system('simulink')` và `load_system('simulink_extras')`, nếu không sẽ lỗi "Invalid NewBlock".
5. Mỗi bước xong phải chạy kiểm tra theo **mục 7 (tiêu chí nghiệm thu)** trước khi sang bước sau.
6. Mọi thông số bài báo không cho mà phải tự chọn: ghi vào `E:\DKNM\v2\GIA_DINH.md` (giá trị, lý do).

---

## 1. Hiện trạng mô hình `R2022b\Improved_APF.slx` (đã kiểm tra)

Mô hình chỉ có **1 leader + 1 follower**, chỉ phần giữ đội hình, **không có APF**. Cấu hình: Stop Time 10 s, solver VariableStepAuto.

### 1.1 Khối và dây (cổng đánh số từ 1)

**Leader**
- `Constant1` = `[55;0;200]` (lệnh [Vc; ψc; hc]) → `Demux1` → `Lead Mod` in1 (Vc), in2 (Psi_c), in3 (hc).
- `Lead Mod`: 3 `Transfer Fcn`: Vc→`1/(3s+1)` → out1 V; Psi_c→`1/(s²+2s+1)` → out2 Psi; hc→`1/(s²+2.9s+1)` → out3 h.
- `Lead Mod` out1..3 → `X,Y,h,V,Psi,Psi_dot_Calc` in1 (V), in2 (Psi), in3 (h).
- `X,Y,h,V,Psi,Psi_dot_Calc` (bên trong): `Integrator` (IC 0) của V·cosψ → X; `Integrator1` (IC 100) của V·sinψ → Y; `Transfer Fcn` `s/(0.01s+1)` của ψ → ψ̇; `Mux` → out1 = `[X;Y;h;V;ψ;ψ̇]`.
- → `Demux2`: out1 X_L → `Mux2`:1, `Scope6`; out2 Y_L → `Mux2`:2; out3 h_L → `Sum`:1, `Mux2`:3; out4 V_L → `Relative_Pos_CALC`:3, `Goto6` (tag V_L); out5 ψ_L → `Relative_Pos_CALC`:4, `Goto5` (tag Psi_L); out6 không nối.
- `Mux2` → `To Workspace` (`Leader_pos`, Array).

**Follower**
- `Constant3` = `[35;0;200]` → `Sum1`:1; `From11` (tag State) → `Sum1`:2; `Sum1` → `Manual Switch`:1, `Scope1`; `Constant2` = `[35;0;200]` → `Manual Switch`:2 (sw = 1: vòng kín).
- `Manual Switch` → `Demux` → `F1 Mod` in1..3 (giống hệt `Lead Mod`) → `X,Y,h,V,Psi,Psi_dot_Calc1` (IC X = 0, Y = 100) → `Demux3`.
- `Demux3`: out1 → `Mux3`:1; out2 → `Mux3`:2; out3 h_W → `Sum`:2, `Mux3`:3; out4 V_W → `Relative_Pos_CALC`:5, `Goto8` (V_W); out5 ψ_W → `Relative_Pos_CALC`:6, `Goto7` (Psi_W); out6 ψ̇_W → `Relative_Pos_CALC`:7, `Goto9` (Psidot_W).
- `Mux3` → `To Workspace1` (`F1_pos`).

**Đo tương đối và điều khiển**
- `Relative_Pos_CALC` (MATLAB Function): `xdot = V_L*cos(psi_L-psi_W) + psidot_W*y - V_W; ydot = V_L*sin(psi_L-psi_W) - psidot_W*x;` in1 x ← `Integrator`, in2 y ← `Integrator1`; out1 → `Integrator` (IC 100) → x; out2 → `Integrator1` (IC 100) → y. x → `Goto1` (X), y → `Goto2` (Y).
- `Sum` (dấu `|-+`): Z = h_W − h_L → `Goto3` (Z), `Transfer Fcn` `s/(0.01s+1)` → ξ → `Goto4` (Xi).
- `MATLAB Function` (13 vào): X, Y, Z, xi, psi_L, V_L, psi_W, V_W, psidot_W, x_c, y_c, z_c (từ `Rated Dist`=[100;100;0] qua `Demux4`), e_int (từ `From9`). Ra: `e_dot = [x_c−X; y_c−Y; z_c−Z; psi_L−psi_W; V_L−V_W]` → `Integrator2` (IC zeros(5,1)) → `Goto` (e_int); `X_X = [X; e_x_int; V_W; e_v_int]` → `Gain`; `X_Y = [Y; e_y_int; psi_W; e_psi_int; psidot_W]` → `Gain2`; `X_Z = [Z; xi; e_z_int]` → `Gain1`. Thứ tự e_int: [e_x, e_y, e_z, e_psi, e_v].
- `Gain` = `[3.98,-1.57,-0.23,-0.79]` (K_X), `Gain2` = `[0.01,-5,-400,100,-100]` (K_Y), `Gain1` = `[-32.31,-6.51,33.07]` (K_Z), kiểu Matrix(K*u).
- `Mux1` in1 ← `Gain` (ΔVc), in2 ← `Gain2` (Δψc), in3 ← `Gain1` (Δhc) → `Goto10` (State).
- Tất cả Goto đang ở Tag visibility = **local**.

### 1.2 Những gì đã khớp bài báo
Hằng số thời gian Bảng 3, ba ma trận K (đã đối chiếu dấu trên PDF), khoảng cách đặt Bảng 1, pt (3), định nghĩa sai lệch pt (16), (26), (31) (e_x = x_c − x, e_y = y_c − y, e_z = z_c − z, e_ψ = ψL − ψW, e_v = v_L − v_W).

### 1.3 Lỗi và thiếu sót (đã xác minh bằng mô phỏng)
1. **Kênh X mất ổn định.** K_X của bài báo thiết kế cho mô hình **không thứ nguyên** nhưng bị nhân vào đại lượng có thứ nguyên. Trị riêng vòng kín kênh X theo ma trận bài báo: 0,034 ± 1,05i (không ổn định); quy đổi thời gian t̂ = t·V0/l thì −0,54 ± 1,84i. Chạy 260 s: V follower dao động −380…540 m/s, phân kỳ sau ~220 s.
2. Điều kiện đầu sai: V, h bắt đầu từ 0 (Transfer Fcn IC = 0); leader và follower cùng vị trí (0,100); `Integrator2` bắt đầu 0 nên lệnh tại t = 0 không bằng 0 (Vc = 433 m/s).
3. Thiếu follower thứ hai, thiếu kịch bản 5.1.1–5.1.4, thiếu giới hạn pt (2), Stop Time quá ngắn.
4. Không có APF (mục 4, 5.2).

---

## 2. Những điều ĐÃ KIỂM CHỨNG (dùng luôn, không cần dò lại)

| # | Kết luận | Bằng chứng |
|---|---|---|
| A | **Chỉ quy đổi K_X**: `KX = V0*KX0.*[1/l, 1/(l*T), 1/V0, 1/(V0*T)]`, l = 100√2 = 141,42 m, V0 = 35 m/s, T = l/V0 = 4,0406 s ⇒ `KX = [0.98500 -0.096160 -0.23 -0.19552]`. **Giữ nguyên K_Y, K_Z.** | Quy đổi cả K_Y làm y vọt lên ~448 m khi rẽ 60°; chỉ quy đổi K_X: y lệch 3,55 m, z lệch 1,25 m, ψ cuối 60,00° |
| B | Thay 6 `Transfer Fcn` trong `Lead Mod`/`F1 Mod` bằng `simulink_extras/Additional Linear/Transfer Fcn (with initial outputs)` (tham số `N, D, Y0, U0`), Y0 = U0 = V0 / 0 / h0 | V, h bắt đầu đúng 35 m/s, 200 m |
| C | Quy ước trục: mô hình lấy ψ = 0 theo trục X, X = ∫V cos ψ, Y = ∫V sin ψ. Với ψW = 0: **x = X_L − X_W, y = Y_L − Y_W** | Kiểm tra trong mô phỏng: X_L − X_W và Y_L − Y_W trùng x, y tới 0,01 m suốt 300 s |
| D | **Khởi động không giật (bumpless):** IC của `Integrator2` phải làm đầu ra bộ điều khiển = 0 tại t = 0: `ex0 = -(KX(1)*x0 + KX(3)*V0)/KX(2)`, `ey0 = -(KY(1)*y0)/KY(2)`, các phần tử khác 0 (khi z0 = 0, ψ0 = 0). Với x0 = y0 = 100: `[940.62; 0.2; 0; 0; 0]` | Thiếu nó: x tụt xuống −20 m lúc khởi động. Có nó: kịch bản 5.1.1 lệch x tối đa **2,56 m** (bài báo < 2 m), 226 bước tính |
| E | Kịch bản leader bằng khối `From Workspace` với `timeseries` 3 cột [V ψ h] thay `Constant1` | Chạy tốt |
| F | Goto5 (Psi_L), Goto6 (V_L) phải đổi sang **global** trước khi gom follower vào subsystem (From bên trong không thấy Goto local bên ngoài). Các tag còn lại để local thì 2 bản copy follower không đụng nhau | Kiểm tra cấu hình tag |

---

## 3. Nhiệm vụ A: hoàn thiện mục 5.1 (giữ đội hình 3 UAV)

Tạo `E:\DKNM\v2\params_51.m`, `E:\DKNM\v2\build_51.m` (copy `R2022b\Improved_APF.slx` → `E:\DKNM\v2\Formation_51.slx` rồi sửa), `E:\DKNM\v2\run_51.m`.

### A0. File thông số `params_51.m` (gán vào InitFcn của mô hình)
```matlab
V0 = 35; h0 = 200; g = 9.81;
tauv = 3; tauha = 0.4; tauhb = 2.5; tauwa = 1; tauwb = 1;
l = 100*sqrt(2); T = l/V0;
KX0 = [3.98 -1.57 -0.23 -0.79];
KX  = V0*KX0.*[1/l 1/(l*T) 1/V0 1/(V0*T)];
KY  = [0.01 -5 -400 100 -100];
KZ  = [-32.31 -6.51 33.07];
XL0 = [0 100];                                % leader [X Y]
RD1 = [100;  100; 0];  RD2 = [100; -100; 0];  % Bang 1, Bang 2
P1  = XL0 - RD1(1:2)';  P2 = XL0 - RD2(1:2)'; % (-100,0), (-100,200)
E1  = [-(KX(1)*RD1(1)+KX(3)*V0)/KX(2); -(KY(1)*RD1(2))/KY(2); 0; 0; 0];
E2  = [-(KX(1)*RD2(1)+KX(3)*V0)/KX(2); -(KY(1)*RD2(2))/KY(2); 0; 0; 0];
if ~exist('scen','var'), scen = 1; end
tt = (0:0.1:300)'; V = V0*ones(size(tt)); psi = 0*tt; h = h0*ones(size(tt));
switch scen
  case 1, V = V0 + 0.2*min(tt,100);                 % 5.1.1: +20 m/s trong 100 s
  case 2, h(tt>=20) = h0 + 50;                      % 5.1.2: +50 m
  case 3, psi(tt>=20) = deg2rad(60);                % 5.1.3: +60 do
  case 4, V(tt>=20) = V0+10; h(tt>=20) = h0+100;    % 5.1.4
          psi(tt>=20) = deg2rad(90); psi(tt>=70) = deg2rad(180);
end
LCMD = timeseries([V psi h], tt);
```
Bài báo không nói thời điểm bắt đầu của 5.1.2, 5.1.3 (chọn 20 s) và không nói dạng tín hiệu (bậc thang hay dốc) của 5.1.2–5.1.4: ghi vào GIA_DINH.md. Nếu sai lệch z ở 5.1.2 lớn hơn nhiều so với bài báo (0,12 m), thử lệnh độ cao dạng dốc.

### A1. Kênh X
`Gain` → `KX`, `Gain2` → `KY`, `Gain1` → `KZ`.

### A2. Điều kiện đầu
- 6 hàm truyền (mục 2B): Vc `N=1, D=[tauv 1], Y0=V0, U0=V0`; ψc `D=[tauwa*tauwb tauwa+tauwb 1], Y0=0, U0=0`; hc `D=[tauha*tauhb tauha+tauhb 1], Y0=h0, U0=h0`. Lấy N, D bằng biến, không gõ số.
- `X,Y,h,V,Psi,Psi_dot_Calc/Integrator` = `XL0(1)`, `/Integrator1` = `XL0(2)`.
- `X,Y,h,V,Psi,Psi_dot_Calc1/Integrator` = `P1(1)`, `/Integrator1` = `P1(2)`.
- `Integrator` (x) = `RD1(1)`, `Integrator1` (y) = `RD1(2)`, `Integrator2` = `E1`, `Rated Dist` = `RD1`, `Constant3` = `Constant2` = `[V0;0;h0]`.

### A3. Follower thứ hai
1. `Goto5`, `Goto6`: `TagVisibility` = `global`.
2. Gom toàn bộ khối follower (mọi khối ở mục 1.1 phần Follower và Đo tương đối/điều khiển, kể cả Goto/From trừ Goto5, Goto6, các Scope, `X&Y&Z`, `XY Graph`, `Mux`, `Mux3`, `To Workspace1`) thành subsystem `Follower1` (`Simulink.BlockDiagram.createSubsystem`). Ba dây từ `Demux2` out3 (h_L), out4 (V_L), out5 (ψ_L) thành 3 Inport.
3. Copy thành `Follower2`, nối 3 Inport vào cùng `Demux2` out3/4/5.
4. `Follower2`: `Rated Dist` = `RD2`, `Integrator` = `RD2(1)`, `Integrator1` = `RD2(2)`, `Integrator2` = `E2`, Calc1 `Integrator` = `P2(1)`, `Integrator1` = `P2(2)`, `To Workspace1` = `F2_pos`.
5. Nên dùng mask cho subsystem (tham số RD, P, E, tên biến xuất) để 2 bản chỉ khác tham số.

### A4. Kịch bản
Thay `Constant1` bằng `From Workspace` (`VariableName` = `LCMD`), giữ dây vào `Demux1`. Stop Time = 300.

### A5. Giới hạn pt (2)
Trong mỗi `Lead Mod`/`F1 Mod`, giữa Inport và hàm truyền: Vc → `Saturation` [Vmin, Vmax] → `Rate Limiter` ±a_max; ψc → `Rate Limiter` ±g·tan φmax / V0; hc → `Rate Limiter` ±V0·tan θmax. Bài báo không cho số: đề xuất φmax = 30°, θmax = 15°, Vmin = 20, Vmax = 70 m/s, a_max = 5 m/s² và ghi vào GIA_DINH.md. Sau khi thêm, chạy lại cả 4 kịch bản, kết quả không được xấu hơn tiêu chí mục 7.

### A6. Ghi dữ liệu và vẽ (`run_51.m`)
Chạy `scen = 1..4` (gán `scen` vào base workspace trước `sim`, hoặc dùng `Simulink.SimulationInput` + `setVariable`). Bật Signal Logging cho: x, y, Z, V, ψ, h của leader và từng follower. Vẽ và lưu PNG vào `E:\DKNM\v2\results\`:

| Kịch bản | Hình bài báo | Nội dung |
|---|---|---|
| 5.1.1 | Hình 16, 17 | V, ψ, h của 3 UAV; khoảng cách x, y, z mỗi follower |
| 5.1.2 | Hình 18, 19 | như trên |
| 5.1.3 | Hình 20, 21, 22 | như trên + quỹ đạo |
| 5.1.4 | Hình 23–26 | như trên + quỹ đạo 3D (`plot3`) và nhìn từ trên |

Xuất thêm bảng số `results_51.csv`: sai lệch lớn nhất |x − x_c|, |y − y_c|, |z| cho từng follower, từng kịch bản.

---

## 4. Nhiệm vụ B: APF cải tiến, 1 UAV (mục 4.1, 5.2.1)

Làm riêng `E:\DKNM\v2\APF_single.slx` (hoặc script `apf_single.m` dùng mô hình dẫn đường pt (1) với Euler bước 0,05 s; nên làm script trước để gỡ lỗi nhanh, rồi chuyển công thức vào MATLAB Function).

**Mô hình UAV:** dùng lại `Lead Mod` (3 hàm truyền có IC) + `X,Y,h,V,Psi,Psi_dot_Calc`. Lệnh: Vc = 35, hc = 400, ψc từ khối APF.

**Dữ liệu (Bảng 5–8):**
- UAV: (0, 0, 400), 35 m/s, ψ0 = 45°.
- Vật cản: (500, 450, 400) R = 150; (800, 1000, 400) R = 150; (1400, 1200, 400) R = 100.
- Quỹ đạo: (0,0,400) → (2000,2000,400) ⇒ p_traj = (0,0), ξ_traj = atan2(2000,2000) = 45°.
- K_mpf = 1, K_traj = 2, K_alert = 0,75, K_Fl = 0,8, σ = 1,3·R_obs.

**Khối `APF_Guidance` (MATLAB Function).** Vào: p_i = [X;Y], ψ, V, OBS (n×3: x, y, R), p_traj, ξ_traj, mode_prev (qua Unit Delay hoặc biến `persistent`). Ra: ψc, mode. Công thức (2D, đọc từ tr. 256–258 bài báo):

- (39) R_min = V² / (g·tan φmax).
- (38) S = −(v/‖v‖)·d_s, với v là vận tốc UAV (vật cản đứng yên nên v° = v), d_s < R_min.
- (36) J = K_mpf · exp[−Γ·(‖p_obs − p_i + S‖/σ)²].
- d_c = p_obs − p_i + S; η = góc giữa d_c và v, thuộc [−π, π].
- (37) Γ = (1 − Γ0)·sin²η + Γ0; Γ0 = (σ/(σ + R_min − d_s))² nếu |η| < π/2, ngược lại Γ0 = (σ/(σ + d_s))².
- (40) F_obs = −J·(2/σ²)·[d_c − (1 − Γ0)·cos η·(‖d_c‖/‖v‖)·v]. **Đọc lại pt (40) trên tr. 256 của main.pdf để xác nhận số hạng thứ hai** (bản trích chữ bị mất định dạng). Kiểm tra dấu: lực phải đẩy UAV ra xa vật cản.
- (41) Δξ = (2/π)·ξ_max·arctan{(K_traj/R_obj)·[e_x·(p_i − p_traj)·sin ξ_traj − e_y·(p_i − p_traj)·cos ξ_traj]}; F_traj = [cos(ξ_traj + Δξ), sin(ξ_traj + Δξ)]. **Kiểm tra dấu**: khi UAV lệch sang trái quỹ đạo, Δξ phải kéo về phải. Nếu ngược, đổi dấu trong ngoặc.
- (42) Bắt đầu tránh: d_obs = p_i − p_obs; d_iv = (v/‖v‖)·d_obs; điều kiện −K_alert·(R_min + σ) < d_iv < 0.
- (43) Kết thúc tránh: d_it = traj·d_obs (traj là vector đơn vị dọc quỹ đạo); điều kiện d_it > σ.
- (44) F = Σ F_obs (các vật cản đang trong danh sách tránh) + (K_Fl/σ_max)·F_traj.
- (45)–(46) v_i = V·F/‖F‖; ψc = atan2(v_iy, v_ix). **Phải mở góc liên tục**: `psi_c = psi + wrapToPi(atan2(Fy,Fx) - psi)`, nếu không ψc nhảy ±2π và hàm truyền quay vòng.
- (47) Thoát cực trị địa phương: nếu vị trí gần như không đổi (hoặc ‖F‖ ≈ 0) thì F_repx = a·F_rep·cos α, F_repy = b·F_rep·sin α, a = 0,8, b = 1,2 (α là góc vận tốc với trục x).
- Khi không có vật cản nào trong danh sách: F = F_traj (UAV bám quỹ đạo).

**Thông số bài báo không cho (tự chọn, ghi vào GIA_DINH.md):** φmax (đề xuất 30° ⇒ R_min ≈ 216 m ở 35 m/s), d_s (đề xuất 0,5·R_min), ξ_max ∈ (0, π/2) (đề xuất π/3), R_obj (đề xuất 100 m), σ_max (đề xuất max σ của các vật cản). Lưu ý: Bảng 5 ghi K_alert = 0,75 nhưng lời văn sau pt (43) yêu cầu K_alert > 1. Chạy cả 0,75 và một giá trị > 1 (ví dụ 1,5), chọn cái cho kết quả giống Hình 28 và ghi lại.

**Đầu ra:** hình giống Hình 27 (môi trường: vật cản là hình tròn/hình cầu, quỹ đạo) và Hình 28 (quỹ đạo UAV đi vòng qua vật cản rồi về lại đường bay), đồ thị mode theo thời gian, khoảng cách nhỏ nhất tới từng vật cản.

---

## 5. Nhiệm vụ C: đội hình + tránh vật cản (mục 4.2, 4.3, 5.2.2)

Copy `Formation_51.slx` → `E:\DKNM\v2\Formation_APF_52.slx`, thông số `params_52.m`.

**Dữ liệu (Bảng 9–11):**
- Leader (0, 0, 400), follower 1 (−100, 0, 400), follower 2 (100, 0, 400), cùng 35 m/s, ψ0 = 0. h0 = 400.
- Vật cản: (600, 50), (1200, −50), (1800, 50), cao 400, R = 100 cả ba.
- Quỹ đạo leader: (0,0,400) → (3000,0,400) ⇒ ξ_traj = 0.
- Đội hình chữ V, khoảng cách đặt như 5.1: RD1 = [100; 100; 0], RD2 = [100; −100; 0]. Lúc đầu UAV chưa ở đội hình (bài báo: xếp hàng ở điểm xuất phát rồi tạo chữ V).
- Theo quy ước mục 2C: x, y tương đối ban đầu = X_L − X_W, Y_L − Y_W ⇒ follower 1: (100, 0), follower 2: (−100, 0). Đặt IC `Integrator`/`Integrator1` và `E1`, `E2` theo công thức mục 2D với x0, y0 này.
- Quỹ đạo dịch cho follower (Hình 11): traj1, traj2 song song với traj, cách D = 100 m. Follower có y_c = +100 nằm ở Y_L − 100 ⇒ traj1 là y = −100; follower còn lại traj2 là y = +100. Kiểm tra lại bằng hình học mô phỏng.

**Thêm khối:**
| Khối mới | Ở đâu | Vào | Ra |
|---|---|---|---|
| `APF_L` (cùng code `APF_Guidance`) | mức ngoài | `Demux2` out1, out2 (X_L, Y_L), out5 (ψ_L), out4 (V_L); OBS; quỹ đạo traj | ψc_L, mode_L |
| `APF_F` | trong mỗi `Follower` | `Demux3` out1, out2, out5, out4; OBS; traj1 hoặc traj2 | ψc_APF, mode |
| `Switch` | trong mỗi `Follower` | in1 = ψc_APF, in2 = mode (`u2 > 0.5`), in3 = `Demux` out2 (ψc từ H∞) | → `F1 Mod` in2 |

**Đổi dây:**
1. Leader: bỏ dây `Demux1` out2 → `Lead Mod` in2; nối `APF_L` ψc_L → `Lead Mod` in2. Ở 5.2 leader luôn lái theo trường quỹ đạo + vật cản. Vc = 35, hc = 400 vẫn từ `From Workspace`/Constant.
2. Follower: bỏ dây `Demux` out2 → `F1 Mod` in2; đi qua `Switch` như bảng trên. **Kênh tốc độ và độ cao luôn từ H∞** (mục 4.3: chỉ tắt bộ giữ hướng).
3. Thêm cổng `mode` vào `MATLAB Function` và sửa 2 dòng để tích phân không dồn khi đang tránh:
   ```matlab
   e_y_dot   = (1-mode)*(y_c - Y);
   e_psi_dot = (1-mode)*(psi_L - psi_W);
   ```
4. Mỗi UAV tự tính mode theo pt (42)–(43) (Hình 13). Lời văn Case 1/2 lại nói leader vào chế độ tránh thì cả đội hình vào; mặc định làm theo từng UAV, nếu kết quả khác Hình 30–31 thì thử mode chung = OR của 3 UAV. Ghi lại lựa chọn.

**Case 1 / Case 2 (Hình 32–33):** bài báo không cho tọa độ. Case 1: dùng Bảng 10 (khoảng cách giữa vật cản lớn hơn điều kiện tới hạn ⇒ mode về 0 giữa hai vật cản). Case 2: dời vật cản cho gần nhau hơn (ví dụ cách 300 m theo x) để vừa qua vật cản trước đã thỏa điều kiện bắt đầu của vật cản sau ⇒ mode giữ 1 liên tục. Vẽ quỹ đạo và mode của leader theo thời gian cho mỗi case. Ghi tọa độ đã chọn.

**Đầu ra:** Hình 29 (môi trường 3D), Hình 30 (quỹ đạo 3 UAV, quỹ đạo kế hoạch màu đen, leader xanh dương, follower 1 xanh lá, follower 2 đỏ), Hình 31 (chi tiết, đánh dấu 3 điểm UAV gần nhau nhất), Hình 32–33 (Case 1, 2: quỹ đạo + mode). Bảng `results_52.csv`: khoảng cách nhỏ nhất UAV–tâm vật cản, khoảng cách nhỏ nhất giữa các UAV, thời gian về lại đội hình (|x − x_c| < 5 m và |y − y_c| < 5 m).

---

## 6. Cấu trúc thư mục đầu ra
```
E:\DKNM\v2\
  params_51.m  build_51.m  run_51.m  Formation_51.slx
  apf_single.m (hoặc APF_single.slx)  params_521.m
  params_52.m  build_52.m  run_52.m  Formation_APF_52.slx
  APF_Guidance.m        % cùng code dùng trong MATLAB Function, để thử độc lập
  run_all.m             % chạy tất cả, lưu toàn bộ hình và bảng
  GIA_DINH.md           % mọi giá trị tự chọn + lý do
  BAO_CAO_KET_QUA.md    % bảng so sánh với số liệu bài báo (mục 7)
  results\  Fig16.png ... Fig33.png, results_51.csv, results_52.csv
```

---

## 7. Tiêu chí nghiệm thu (so với bài báo)

| Kịch bản | Bài báo | Yêu cầu tối thiểu |
|---|---|---|
| Không cơ động | đội hình đứng yên | x, y, z giữ đúng 100/±100/0 m, sai lệch < 0,01 m (đã đạt) |
| 5.1.1 tăng tốc 20 m/s | lệch x < 2 m, về đặt trong 100 s | lệch x ≤ 3 m (đã thử: 2,56 m); V follower = V leader khi ổn định; y, z không đổi |
| 5.1.2 lên 50 m | lệch z lớn nhất 0,12 m, về 0 sau 100 s | z về 0; x, y không đổi; ghi lệch z lớn nhất |
| 5.1.3 rẽ +60° | follower ngoài: x lớn nhất 103 m, y nhỏ nhất 95,3 m; follower trong: x lớn nhất 104,6 m, y nhỏ nhất 97 m | ψ cuối cả 3 UAV = 60° ± 0,1°; sai lệch cùng bậc vài mét; về đặt sau quá độ |
| 5.1.4 kết hợp | lệch x 8,3 / 7,5 m, y 11,2 / 10,6 m | cùng bậc độ lớn, ổn định, về đặt |
| 5.2.1 | UAV vòng qua 3 vật cản rồi về đường bay (Hình 28) | khoảng cách tới tâm mỗi vật cản luôn > R_obs (nên ≥ σ); về lại đường bay sau vật cản cuối |
| 5.2.2 | 3 UAV tránh vật cản, không va nhau, về chữ V (Hình 30–31) | như trên cho cả 3 UAV; khoảng cách giữa 2 UAV bất kỳ luôn > 20 m; về đội hình sau vật cản cuối |
| Case 1 / Case 2 | mode chuyển 0/1 giữa hai vật cản (Case 1), giữ 1 liên tục (Case 2) | đồ thị mode thể hiện đúng hai hành vi |

Nếu không đạt, ghi rõ trong `BAO_CAO_KET_QUA.md`: lệch bao nhiêu, đã thử gì, nguyên nhân nghi ngờ. **Không chỉnh số liệu để khớp bài báo.**

---

## 8. Bẫy đã gặp hoặc dễ gặp
1. Nhân K_X gốc vào đại lượng có thứ nguyên: mất ổn định (mục 1.3).
2. Quy đổi luôn K_Y/K_Z: kênh Y vọt lố rất lớn. Chỉ quy đổi K_X.
3. Quên IC `Integrator2` (bumpless): giật mạnh lúc khởi động hoặc khi đổi vị trí đầu.
4. IC vị trí tuyệt đối không khớp IC x, y tương đối: đồ thị quỹ đạo sai dù bộ điều khiển chạy đúng.
5. Bảng 4 của bài báo lấy hướng bay theo trục y, mô hình theo trục X: không chép nguyên tọa độ Bảng 4 cho 5.1 (dùng P1 = (−100,0), P2 = (−100,200) như `params_51.m`). Bảng 9–11 (5.2) đã theo trục x, dùng được trực tiếp.
6. Goto local + gom subsystem: From bên trong mất tín hiệu Psi_L, V_L (đổi Goto5, Goto6 sang global).
7. `atan2` cho ψc không mở góc: nhảy ±2π.
8. Tích phân e_y, e_ψ dồn trong lúc tránh vật cản: follower giật khi bật lại H∞.
9. `replace_block` báo "Invalid NewBlock": chưa `load_system('simulink')`/`load_system('simulink_extras')`.
10. `To Workspace` dạng Array 3 chiều: dùng `squeeze(...)` trước khi vẽ.
11. Scope2 có cảnh báo `ActiveDisplayYMinimum` khi nạp: vô hại, có thể đặt lại giới hạn trục.
12. Mô hình gốc `Improved_APF.slx` (R2025a) không mở được trên R2022b: luôn làm từ `R2022b\Improved_APF.slx`.

---

## 9. Mâu thuẫn và chỗ thiếu trong bài báo (phải xử lý và ghi lại)
- K_alert = 0,75 (Bảng 5) và yêu cầu K_alert > 1 (lời văn).
- Không có giá trị: φmax, θmax, ξ_max, d_s, R_obj, σ_max, các giới hạn pt (2), thời điểm và dạng lệnh của 5.1.2–5.1.4, tọa độ vật cản Case 2.
- Pt (32) không khớp hẳn pt (31) (hàng cuối dùng e_y/s thay e_v/s); mô hình hiện tại theo pt (31), đúng.
- Bài báo dùng Simulink 2019b; công thức K_X là cho mô hình không thứ nguyên (mục 2.2.3 bài báo).
- Phương án chuẩn hơn cho K_X (tùy chọn, làm sau khi mọi thứ chạy): giải lại LMI kênh X bằng `mincx` trên mô hình có thứ nguyên theo pt (19)–(24), (32)–(34), so sánh với K_X quy đổi.
