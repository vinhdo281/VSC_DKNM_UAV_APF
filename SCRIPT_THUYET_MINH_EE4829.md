# Kịch bản thuyết minh trình bày Báo cáo Bài tập lớn (10 Slide)

- **Học phần:** EE4829 – Điều khiển nối mạng (2026.1) | **Mã lớp:** 173132
- **Giảng viên hướng dẫn:** TS. Phạm Văn Tuynh
- **Đề tài:** Điều khiển giữ đội hình đa UAV và tránh vật cản bằng trường thế nhân tạo cải tiến (*Improved APF*)
- **Bài báo gốc:** Hanlin Sheng et al., *"New multi-UAV formation keeping method based on improved artificial potential field"*, *Chinese Journal of Aeronautics*, 36(11), 2023, pp. 249–270.
- **File slide sử dụng:** [`Slide_EE4829_MultiUAV_ImprovedAPF_10slides.pptx`](Slide_EE4829_MultiUAV_ImprovedAPF_10slides.pptx) *(lưu ý: chèn video mô phỏng vào **Slide 9 — áp cuối** trước khi chiếu)*
- **Thời lượng dự kiến:** ~10 – 12 phút (khoảng 1 phút/slide, chừa 30–45 giây cho video demo ở Slide 9)

---

## Phân công trình bày gợi ý (2 thành viên)

| Phần | Slide phụ trách | Nội dung chính | Người trình bày gợi ý | Thời lượng |
|---|---|---|---|---|
| **Phần 1** | **Slide 1 – 5** | Giới thiệu, mô hình toán, kiến trúc Simulink, chẩn đoán lỗi `KX` và kết quả giữ đội hình Mục 5.1 | **Phan Nhật Dũng** (MSSV: 20236130) | ~5.5 phút |
| **Phần 2** | **Slide 6 – 10** | Đối chứng `H∞` vs. `LQR`, Improved APF & `K_alert` (5.2.1), chuyển mạch 3 UAV (5.2.2), Demo video & Kết luận | **Đỗ Hiểu Vinh** (MSSV: 20236368) | ~6.0 phút |

> **Mẹo trình bày:** Hai bạn có thể hoán đổi Phần 1 / Phần 2 tùy ý. Các câu chữ dưới đây viết theo văn phong nói tự nhiên, mạch lạc; không cần đọc thuộc từng chữ mà bám đúng các ý chính và con số chốt trong phần **[Điểm nhấn cần chỉ trên slide]**.

---

## PHẦN 1: MÔ HÌNH, CHẨN ĐOÁN LỖI & GIỮ ĐỘI HÌNH (SLIDE 1 – 5)
**Người trình bày:** Thành viên 1 (*Phan Nhật Dũng*)

### Slide 1 — Trang bìa (~30 giây)
> **Lời thuyết minh:**
> "Em xin kính chào thầy Phạm Văn Tuynh cùng toàn thể các bạn. Nhóm chúng em gồm hai thành viên là em, Phan Nhật Dũng, và bạn Đỗ Hiểu Vinh. Hôm nay nhóm xin phép trình bày báo cáo bài tập lớn học phần Điều khiển nối mạng với đề tài: **Điều khiển giữ đội hình đa UAV và tránh vật cản bằng trường thế nhân tạo cải tiến (Improved APF)**, dựa trên công trình của tác giả Hanlin Sheng và cộng sự đăng trên tạp chí *Chinese Journal of Aeronautics* năm 2023.
>
> Trong bài tập lớn này, nhóm triển khai phương án tái tạo chuẩn bộ điều khiển $H_\infty$ kết hợp thuật toán Improved APF làm trục chính, đồng thời xây dựng thêm bộ điều khiển LQR có thứ nguyên để đối chứng định lượng khách quan."

---

### Slide 2 — Tổng quan bài toán & Mô hình toán học Leader–Follower (~1 phút)
> **[Điểm nhấn cần chỉ trên slide]:** 4 thẻ số liệu trên cùng (`3 UAV`, `216.2 m`, `7 kịch bản`, `2 Bộ ĐK`), sơ đồ không gian trạng thái 3 kênh bên phải và 4 đóng góp kỹ thuật ở góc dưới phải.
>
> **Lời thuyết minh:**
> "Về tổng quan bài toán: nhóm xét đội hình **3 UAV cánh cố định** bay theo cấu hình chữ V đối xứng gồm 1 Leader và 2 Follower, với khoảng cách đặt danh định $x_c = 100\text{ m}$ và $y_c = \pm 100\text{ m}$. Vì đặc thù UAV cánh cố định bay ở tốc độ hành trình $V_0 = 35\text{ m/s}$ và góc nghiêng giới hạn $\varphi_{\max} = 30^\circ$, bán kính lượn cực tiểu của UAV lên tới $R_{\min} \approx 216{,}2\text{ m}$ — tức UAV không thể đứng yên hay rẽ gắt tại chỗ như quadrotor.
>
> Nhóm tiến hành kiểm chứng toàn diện **7 kịch bản** thuộc Mục 5 của bài báo, chia làm 3 nhóm: giữ đội hình 3 UAV (Mục 5.1 với 4 kịch bản), 1 UAV tránh 3 vật cản (Mục 5.2.1), và kết hợp 3 UAV vừa giữ chữ V vừa né vật cản (Mục 5.2.2 với 2 trường hợp khoảng cách vật cản).
>
> Về mặt mô hình toán học ở nửa dưới slide: từ hệ 5 phương trình động học Autopilot với các vòng trong bậc 1 cho vận tốc ($\tau_v = 3\text{ s}$) và bậc 2 cho góc hướng ($\tau_\psi = 1\text{ s}$), độ cao ($\tau_{ha} = 0{,}4\text{ s}, \tau_{hb} = 2{,}5\text{ s}$), bài báo tuyến tính hóa quanh điểm cân bằng và **vô thứ nguyên hóa** theo độ dài chuẩn $l \approx 141{,}42\text{ m}$ và thời gian chuẩn $T = l / V_0 \approx 4{,}04\text{ s}$. Như thấy ở hình bên phải, mô hình tách thành **3 kênh độc lập X, Y, Z** để tổng hợp bộ điều khiển $H_\infty$. Từ quá trình tái tạo, nhóm đã giải quyết được 4 vấn đề cốt lõi liệt kê ở góc dưới phải mà chúng em sẽ phân tích sâu ở các slide tiếp theo."

---

### Slide 3 — Kiến trúc hệ thống & Kỹ thuật cài đặt Simulink (~1 phút)
> **[Điểm nhấn cần chỉ trên slide]:** Sơ đồ phân cấp Leader (`APF_L`) → Follower (`H∞` + `APF_F` + `Switch kênh Y`) bên trái, ảnh Simulink `Formation_APF_52.slx` và bảng tham số tự chọn bên phải.
>
> **Lời thuyết minh:**
> "Trên cơ sở mô hình 3 kênh đó, nhóm xây dựng kiến trúc điều khiển phân cấp hoàn chỉnh trên MATLAB/Simulink R2022b như sơ đồ bên trái. Ở tầng trên, Leader bám quỹ đạo chuẩn thông qua khối `APF_L` và cụm động học `Lead Mod`, sau đó phát trạng thái $(V_L, \psi_L, h_L, p_{nL}, p_{eL})$ cho các Follower. Tại mỗi Follower, khối `Relative Pos Calc` tính sai lệch tương đối $(x, y, z)$ để bộ điều khiển $H_\infty$ bám đội hình, chạy song song với khối tránh vật cản `APF_F` trên quỹ đạo ảo song song $\pm 100\text{ m}$.
>
> Khi dựng mô hình thực tế từ file gốc chỉ có 1 Leader–1 Follower, nhóm xử lý 3 điểm kỹ thuật quan trọng:
> - Thứ nhất, chuyển hai tag truyền thông `Goto5 (Psi_L)` và `Goto6 (V_L)` sang chế độ **global** để cả hai Subsystem Follower nhận chung tín hiệu Leader mà không xung đột biến nội bộ.
> - Thứ hai, để **khởi động không giật (Bumpless Start)**, nhóm thay 6 khối `Transfer Fcn` thường bằng loại **có điều kiện đầu** ($Y_0 = U_0 = V_0, 0, h_0$) và tính toán giá trị đầu cho `Integrator2` là $E_i = [940{,}62; \pm 0{,}2; 0; 0; 0]$. Bước này giúp triệt tiêu hoàn toàn xung lệnh giả $V_c(0) = 433\text{ m/s}$ và cú tụt đội hình $-20\text{ m}$ lúc $t = 0$.
> - Thứ ba, các tín hiệu cơ động được đưa qua dạng dốc trơn nằm trong bao bay phương trình (2), đồng thời toàn bộ tham số bài báo không công bố đều được minh bạch hóa trong bảng bên phải."

---

### Slide 4 — Chẩn đoán lỗi mất ổn định kênh X & Quy đổi ma trận KX (~1 phút 15 giây)
> **[Điểm nhấn cần chỉ trên slide]:** Đồ thị phân bố cực (cực đỏ `+0.034 ± 1.05i` bên miền bất ổn vs. cực xanh `-0.134 ± 0.455i` bên miền ổn định) và bảng quy đổi 4 phần tử `KX`.
>
> **Lời thuyết minh:**
> "Một phát hiện rất quan trọng của nhóm trong quá trình tái tạo là **lỗi mất ổn định ở kênh dọc trục X** của mô hình gốc. Như minh họa trên mặt phẳng phức bên trái, nếu dùng nguyên ma trận $K_{X0} = [3{,}98;\; -1{,}57;\; -0{,}23;\; -0{,}79]$ mà bài báo công bố cho mô hình Simulink có thứ nguyên vật lý, hệ kín xuất hiện cặp cực dương $+0{,}034 \pm 1{,}05i$ nằm bên phải trục ảo.
>
> Nguyên nhân là $K_{X0}$ được thiết kế trên hệ **không thứ nguyên** ($\hat{x} = x/l$ và $\hat{t} = t/T$ với $T \approx 4{,}04\text{ s}$). Khi nhân trực tiếp với sai số mét $x$ và tích phân theo giây, độ lợi vị trí bị khuếch đại gấp $4{,}04$ lần và thành phần tích phân bị khuếch đại tới $16{,}3$ lần, khiến vận tốc Follower dao động từ $-380$ đến $+540\text{ m/s}$ và phân kỳ hoàn toàn sau khoảng $220\text{ s}$.
>
> Để khắc phục, nhóm thực hiện phép quy đổi bảo toàn động học theo $(l, T, V_0)$ như bảng bên phải, đưa cặp cực vòng kín về vị trí ổn định $-0{,}134 \pm 0{,}455i$. Đáng chú ý ở khối màu đỏ góc dưới trái: nhóm đã kiểm chứng và chứng minh **chỉ quy đổi $K_X$, giữ nguyên $K_Y$ và $K_Z$** — bởi vì nếu quy đổi cả $K_Y$ theo $(l, T)$, kênh ngang bị tụt độ lợi làm sai lệch $y$ vọt lên tới $448\text{ m}$ khi rẽ $60^\circ$."

---

### Slide 5 — Kết quả Mục 5.1: Giữ đội hình chữ V qua 4 kịch bản cơ động (~1 phút 15 giây)
> **[Điểm nhấn cần chỉ trên slide]:** 4 thẻ chỉ số trên cùng (`2.56 m`, `0.121 m`, `0.000 m`, `≤ 6.98e-5 m`), 3 đồ thị `Fig 17`, `Fig 22`, `Fig 25` và bảng tổng hợp số liệu ở dưới cùng.
>
> **Lời thuyết minh:**
> "Sau khi quy đổi $K_X$ và khởi động không giật, nhóm chạy kiểm chứng cả 4 kịch bản giữ đội hình ở Mục 5.1 và thu được kết quả rất sát với bài báo:
> - Ở **kịch bản 5.1.1** (tăng tốc $+20\text{ m/s}$ dạng dốc $100\text{ s}$, đồ thị `Fig 17`), hai Follower bám đối xứng hoàn toàn, sai lệch dọc tối đa chỉ $2{,}56\text{ m}$ (đạt yêu cầu $\le 3\text{ m}$) và các kênh $y, z$ bằng $0$ tuyệt đối.
> - Ở **kịch bản 5.1.2** (lên cao $+50\text{ m}$), độ lệch độ cao cực đại chỉ đạt **$0{,}121\text{ m}$**, khớp tới $99\%$ so với con số $0{,}12\text{ m}$ trong bài báo gốc và hoàn toàn không gây ảnh hưởng chéo sang kênh $x, y$.
> - Ở **kịch bản 5.1.3** (rẽ hướng $+60^\circ$, đồ thị `Fig 22`), ta quan sát rõ tương tác hình học vòng trong/vòng ngoài khiến sai lệch dọc $x$ của Follower 1 và Follower 2 ngược dấu nhau ($3{,}68\text{ m}$ và $3{,}76\text{ m}$), sau đó cả 3 UAV cùng ổn định chính xác tại góc hướng $60{,}0000^\circ$.
> - Cuối cùng ở **kịch bản 5.1.4** (cơ động kết hợp 3D hình chữ U trên `Fig 25`: tăng tốc $+10\text{ m/s}$, lên cao $+100\text{ m}$ và hai lần rẽ $+90^\circ$), đội hình vẫn duy trì bền vững và hội tụ về sai số xác lập cuối **nhỏ hơn $6{,}98 \times 10^{-5}\text{ m}$** ở tất cả các kịch bản.
>
> Tiếp theo, em xin mời bạn **Đỗ Hiểu Vinh** trình bày phần đối chứng bộ điều khiển, thuật toán tránh vật cản Improved APF và demo mô phỏng."

---

## PHẦN 2: ĐỐI CHỨNG LQR, IMPROVED APF, CHUYỂN MẠCH 3 UAV & DEMO (SLIDE 6 – 10)
**Người trình bày:** Thành viên 2 (*Đỗ Hiểu Vinh*)

### Slide 6 — Đối chứng chuyên sâu: H∞ quy đổi vs. LQR có thứ nguyên (~1 phút)
> **[Điểm nhấn cần chỉ trên slide]:** Biểu đồ cột so sánh (đặc biệt cột độ cao `5.1.2` và `5.1.4` bên phải biểu đồ) và bảng tổng hợp phía dưới.
>
> **Lời thuyết minh:**
> "Em xin cảm ơn bạn Dũng, em là Đỗ Hiểu Vinh và xin tiếp tục phần trình bày. Trước khi đi vào tránh vật cản, nhóm thực hiện đánh giá đối chứng giữa hai phương án điều khiển: trục chính **$H_\infty$ quy đổi (Nhánh A)** và phương án tham chiếu **LQR có thứ nguyên (Nhánh B)**.
>
> Nhìn vào biểu đồ cột và bảng tổng hợp, ta thấy bộ điều khiển LQR có ưu điểm là hội tụ được ngay với lệnh bước nhảy mà không cần dốc trơn, và có khoảng hở tránh vật cản rộng ($35{,}4\text{ m}$). Tuy nhiên, vì LQR thay thế hoàn toàn cấu trúc LMI phương trình (48) của bài báo nên sai số động học lệch rất xa kết quả chuẩn: cụ thể ở bài toán lên cao **5.1.2**, $H_\infty$ quy đổi đạt $0{,}121\text{ m}$ (sát mức $0{,}12\text{ m}$ của bài báo), trong khi LQR vọt lên **$12{,}81\text{ m}$** — sai khác hơn $100$ lần; tương tự ở 5.1.4 sai số $y, z$ của LQR cũng lên tới $25{,}91\text{ m}$ và $25{,}63\text{ m}$. Do đó, nhóm thống nhất sử dụng **$H_\infty$ quy đổi làm trục chính** để tái tạo trung thực bài báo và giữ LQR làm đối chứng bổ trợ."

---

### Slide 7 — Thuật toán Improved APF & Giải trình mâu thuẫn K_alert (Mục 5.2.1) (~1 phút 15 giây)
> **[Điểm nhấn cần chỉ trên slide]:** 4 cơ chế bên trái, bảng so sánh `K_alert = 0.75` vs `1.50` ở góc dưới trái, và hai đồ thị `Fig 28`, `Fig 28_mode` bên phải.
>
> **Lời thuyết minh:**
> "Chuyển sang bài toán tránh vật cản ở Mục 5.2.1: với UAV cánh cố định có bán kính lượn lớn $R_{\min} \approx 216{,}2\text{ m}$, trường thế nhân tạo APF cổ điển thường rẽ quá muộn hoặc bị kẹt tại cực trị địa phương khi bay đối đầu trực diện vật cản. Để khắc phục, bài báo áp dụng 4 cơ chế của **Improved APF**:
> 1. **Dịch tâm trường thế ngược chiều bay** một đoạn $d_s = 0{,}5\,R_{\min}$ để đẩy vùng cảnh báo về phía trước mũi UAV.
> 2. **Biến dạng trường thế bằng hệ số $\Gamma$** theo góc hướng $\eta$: kéo dãn lực đẩy phía trước vật cản và triệt tiêu lực cản ngang ngay khi UAV vừa vượt qua.
> 3. **Dẫn đường về quỹ đạo ảo song song** bằng hàm $\arctan$ trơn, kết hợp **mở góc liên tục** (`atan2` unwrapping) để lệnh góc hướng không bị nhảy bậc $\pm 2\pi$ gây quay vòng $360^\circ$.
> 4. **Thoát cực trị địa phương** theo phương trình (47) bằng hệ số bất đối xứng $a=0{,}8,\; b=1{,}2$ kèm nhiễu ngang $0{,}05$ khi $|\sin\alpha| < 10^{-3}$.
>
> Đặc biệt, khi kiểm chứng thực nghiệm ở `Fig 28` và `Fig 28_mode`, nhóm phát hiện **mâu thuẫn nội tại trong bài báo gốc** về hệ số cảnh báo $K_{\text{alert}}$: Bảng 5 của bài báo ghi $K_{\text{alert}} = 0{,}75$, nhưng lập luận sau phương trình (43) lại yêu cầu $K_{\text{alert}} > 1$. Mô phỏng chứng minh với $K_{\text{alert}} = 0{,}75$, cự ly cảnh báo chỉ khoảng $308\text{ m}$, UAV bật tránh muộn tại $t \approx 10\text{ s}$ và **va chạm vào vật cản 1** với khoảng hở $-14{,}41\text{ m}$. Khi chọn $K_{\text{alert}} = 1{,}50 > 1$, cự ly cảnh báo tăng lên $\approx 617\text{ m}$, bật sớm từ $t \approx 2\text{ s}$, giúp UAV né mượt cả 3 vật cản với khoảng hở tối thiểu $+42{,}32\text{ m}$."

---

### Slide 8 — Kết quả Mục 5.2.2: Phối hợp giữ đội hình & Tránh vật cản 3 UAV (~1 phút 15 giây)
> **[Điểm nhấn cần chỉ trên slide]:** Khối giải pháp Bumpless (trên trái), công thức ngưỡng `563 m` (trên phải), cặp đồ thị `Fig 32` vs `Fig 33` và 4 thẻ nghiệm thu dưới cùng.
>
> **Lời thuyết minh:**
> "Ở bài toán tổng hợp **Mục 5.2.2**, đội hình 3 UAV phải vừa né 3 vật cản bán kính $R = 100\text{ m}$ vừa bảo toàn cấu hình chữ V. Kiến trúc của nhóm áp dụng chiến lược **chỉ ngắt kênh góc hướng (Kênh Y)** để chuyển giữa $\psi_{H_\infty}$ (`mode = 0`) và $\psi_{\text{APF}}$ (`mode = 1`), trong khi hai kênh vận tốc (X) và độ cao (Z) luôn giữ vòng $H_\infty$ bám Leader. Để tránh hiện tượng cuộn tích phân gây xoay gắt $\pm 360^\circ$ lúc đóng mạch về đội hình, khi `mode = 1` bộ điều khiển thực hiện **Bumpless Anti-windup**: ép $e_{y,\text{int}}$ và $e_{\psi,\text{int}}$ bám theo trạng thái cân bằng hiện thời kết hợp bão hòa mềm $\tanh$.
>
> Bên cạnh đó, với $K_{\text{alert}} = 1{,}25$ và $\sigma = 130\text{ m}$, nhóm tính được **ngưỡng khoảng cách tới hạn giữa hai vật cản** là $\Delta X_{\text{crit}} = K_{\text{alert}}(R_{\min} + \sigma) + \sigma \approx 563\text{ m}$. Điều này giải thích rõ hai kịch bản ở `Fig 32` và `Fig 33`:
> - Trong **Case 1** (vật cản cách $600\text{ m} > 563\text{ m}$), UAV kịp thoát vật cản trước rồi mới vào vùng cảnh báo vật cản sau, nên `mode` bật/tắt 3 xung `1 → 0 → 1` lệch pha giữa các UAV, khớp sát Hình 32(b) bài báo.
> - Trong **Case 2** (vật cản cách $350\text{ m} < 563\text{ m}$), UAV đi tiếp vào vùng cảnh báo vật cản sau trước khi thoát khỏi vùng $\sigma$ của vật cản trước, nên `mode` giữ mức `1` liên tục từ $\sim 4{,}5\text{ s}$ đến $\sim 43\text{ s}$, triệt tiêu hoàn toàn dao động đóng/ngắt lặp (chattering).
>
> Kết quả định lượng ở 4 thẻ dưới cùng khẳng định cả hai trường hợp đều đạt: khoảng cách cặp UAV nhỏ nhất **$\ge 29{,}77\text{ m} > 20\text{ m}$**, mọi UAV không va chạm vật cản và tái lập đội hình chữ V với sai số cuối **nhỏ hơn $4 \times 10^{-7}\text{ m}$**."

---

### Slide 9 (Áp cuối) — Demo mô phỏng trực quan thời gian thực (~45 giây – 1 phút)
> **[Hướng dẫn thao tác]:** Trước khi thuyết trình, chèn video mô phỏng quay từ `play_visual_52.m` hoặc Simulink vào khung 16:9 ở giữa Slide 9. Khi chuyển tới Slide 9, nói câu mở đầu rồi **bấm phát video** và thuyết minh song song theo diễn biến trên màn hình.
>
> **Lời thuyết minh (Trước & Trong khi phát video):**
> *"Để thầy và các bạn có cái nhìn trực quan hơn về quá trình phối hợp của cả 3 UAV, sau đây nhóm xin trình chiếu video mô phỏng trực quan thời gian thực cho kịch bản Mục 5.2.2."* *(Bấm phát video)*
>
> - *(Khi 3 UAV tiến vào vùng vật cản đầu tiên)*: "Trên màn hình là 3 góc quan sát đồng thời: bên trái là mặt phẳng 2D X–Y, góc trên phải là không gian 3D (các UAV giữ cùng độ cao $400\text{ m}$), và góc dưới phải là biểu đồ trạng thái `mode` kèm sai số đội hình."
> - *(Khi thấy đường Leader xanh dương, F1 xanh lá, F2 đỏ tách nhau né 3 hình cầu vàng)*: "Có thể thấy khi gặp chướng ngại vật, từng UAV chủ động chuyển `mode = 1` để rẽ tránh theo trường thế Improved APF, giữ khoảng cách liên UAV luôn an toàn trên $29{,}7\text{ m}$ và không cắt mặt nhau."
> - *(Khi qua hết 3 vật cản và `mode` về 0)*: "Sau khi vượt qua vật cản thứ ba, `mode` chuyển mượt về `0` nhờ cơ chế Bumpless Anti-windup; sai số đội hình giảm nhanh về $0$ và cả 3 UAV khóa chặt lại đội hình chữ V đối xứng hoàn hảo."

---

### Slide 10 — Kết luận & Hướng phát triển (~45 giây)
> **[Điểm nhấn cần chỉ trên slide]:** Hai khối Sản phẩm bàn giao (trái) và 3 Hướng phát triển tiếp theo (phải).
>
> **Lời thuyết minh:**
> "Tổng kết lại, nhóm đã hoàn thiện toàn bộ hệ thống mô phỏng trên MATLAB/Simulink R2022b chạy tự động qua `run_all.m`, nghiệm thu đạt $100\%$ các kịch bản Mục 5.1, 5.2.1 và 5.2.2. Những đóng góp kỹ thuật nổi bật gồm việc giải quyết triệt để lỗi mất ổn định kênh X bằng phép quy đổi $K_X$, cài đặt khởi động và chuyển mạch không giật Bumpless, giải quyết mâu thuẫn $K_{\text{alert}} > 1$ cùng ngưỡng $563\text{ m}$, và đối chứng khách quan với bộ điều khiển LQR.
>
> Trong thời gian tới, gắn trực tiếp với môn học Điều khiển nối mạng, nhóm đề xuất 3 hướng phát triển: một là mở rộng trường thế tránh vật cản 3D và vật cản di động; hai là khảo sát độ bền vững của vòng điều khiển $H_\infty$ khi mạng truyền thông Leader–Follower xuất hiện trễ biến thiên theo thời gian và mất gói tin; ba là tích hợp lực đẩy tương hỗ liên UAV để mở rộng cho đội hình số lượng lớn $N$ chiếc.
>
> Phần trình bày của nhóm em đến đây là kết thúc. Em xin trân trọng cảm ơn thầy và các bạn đã chú ý lắng nghe, và rất mong nhận được góp ý cũng như câu hỏi từ thầy và các bạn!"

---

## Phụ lục: Gợi ý trả lời nhanh phần Hỏi – Đáp (Q&A)

1. **Tại sao chỉ quy đổi $K_X$ theo $(l, T, V_0)$ mà giữ nguyên $K_Y, K_Z$?**
   - Vì trong bài báo, kênh X được chuẩn hóa cả độ dài $l$ và thời gian $T$, trong khi ma trận $K_Y, K_Z$ công bố ở Bảng 4 thực chất đã tương thích với mô hình có thứ nguyên (kiểm chứng trực tiếp: nếu quy đổi cả $K_Y$ theo $(l, T)$, độ lợi kênh ngang bị giảm làm sai lệch $y$ vọt lên $\sim 448\text{ m}$ khi rẽ $60^\circ$).
2. **Tại sao ở Mục 5.1.2–5.1.4 nhóm dùng tín hiệu dốc (ramp) thay vì bậc thang (step)?**
   - Do mô hình Autopilot tuân thủ bao bay phương trình (2) có các khối `Rate Limiter` ($\pm 9{,}38\text{ m/s}$, $\pm 0{,}1618\text{ rad/s}$). Tín hiệu bậc thang tức thời làm bão hòa tốc độ bên trong vòng kín $H_\infty$ và cuộn tích phân; lệnh dốc trơn nằm trong bao bay vừa hợp vật lý vừa khớp thời gian quá độ trong Hình 18, 21, 23 của bài báo.
3. **Tại sao khi `mode = 1` lại phải ép tích phân $e_{y,\text{int}}, e_{\psi,\text{int}}$ bám cân bằng thay vì đóng băng (freeze)?**
   - Khi UAV bay vòng tránh vật cản, góc $\psi_W$ và sai số $y$ biến thiên lớn; nếu chỉ đóng băng giá trị tích phân cũ trước lúc tránh thì khi đóng mạch lại về `mode = 0`, độ lệch tích lũy tạo xung lệnh lớn làm UAV xoay $\pm 360^\circ$. Ép bám trạng thái cân bằng $(0{,}002\,Y,\; 4{,}01\,\psi_W + \dot{\psi}_W)$ đảm bảo $u_{H_\infty} \approx 0$ tại thời điểm chuyển mạch về.
4. **Tại sao ở Case 1 Mục 5.2.2, Follower 2 có khoảng cách tới Obs 3 là $107{,}32\text{ m}$ (hơi nhỏ hơn $\sigma = 130\text{ m}$)?**
   - Vật cản 3 có bán kính thật $R_{\text{obs}} = 100\text{ m}$, còn $\sigma = 130\text{ m}$ là vùng đệm ảnh hưởng mềm. Giá trị $107{,}32\text{ m} > 100\text{ m}$ vẫn đảm bảo an toàn tuyệt đối (không va chạm), xảy ra do F2 đi vòng phía dưới cùng phía Leader ngay trước khi hồi phục đội hình. Ở Case 2, toàn bộ 3 UAV đều đạt $\ge 134{,}52\text{ m} > \sigma$.
5. **Nếu xét trễ truyền thông mạng (EE4829) từ Leader tới Follower thì ảnh hưởng gì?**
   - Trễ truyền $V_L, \psi_L, p_{nL}$ sẽ làm sai lệch tương đối $(x, y)$ bị trễ pha, dễ làm tăng quá độ khi Leader cơ động gắt (5.1.3/5.1.4) hoặc làm chậm pha tách đội hình khi tránh vật cản; hướng khắc phục là tổng hợp bộ điều khiển $H_\infty$ bền vững có xét biên trễ $\tau(t)$ hoặc bộ dự đoán trạng thái Leader.
