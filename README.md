# Annoying Uncle Punch Game - iOS Native Swift (SceneKit + SwiftUI)

Game giải tỏa căng thẳng đấm chú vui nhộn (phỏng theo game **"Annoying Uncle Punch Game"** trên App Store), được xây dựng **100% Native Swift** dành cho iOS (iPhone & iPad) bằng **SceneKit 3D Physics Engine** kết hợp **SwiftUI**.

---

## 📸 Tổng quan tính năng game

1. **Góc nhìn thứ nhất (First-Person Telescopic Punch Arm):**
   - Cánh tay đấm lò xo / gậy co giãn đàn hồi kéo dài từ góc dưới màn hình.
   - Thao tác cảm ứng mượt mà: **Chạm (Tap)** để tung cú đấm tức thì hoặc **Vuốt (Drag)** để ngắm tâm bắn (Aiming Crosshair) rồi thả tay để đấm.
   - Cánh tay bung ra cực nhanh và co giật đàn hồi (Elastic spring recoil) tự nhiên.

2. **Vật lý Ragdoll hài hước & Biểu cảm ngộ nghĩnh (Cartoon Ragdoll & Expressions):**
   - Tạo hình nhân vật 3D chú chó/chú vàng & hồng hoạt hình đặc trưng.
   - Khi chưa bị đấm: nhân vật thực hiện các cử chỉ khiêu khích hài hước (lắc hông, vẫy tay khiêu khích, lắc lư trên cột cao).
   - Khi bị đấm trúng: chuyển ngay sang chế độ **Dynamic Ragdoll Physics** — mắt lồi to, miệng há hốc, sao vàng xoay quanh đầu (`dizzy stars`), toàn thân bay lộn nhào nhiều vòng trên không trung theo lực đấm!
   - Hiệu ứng truyện tranh comic 3D pop-up: *"WHAM!"*, *"POW!"*, *"K.O.!"*, *"KABOOM!"*.

3. **Hệ thống màn chơi đa dạng (Levels & Scenarios):**
   - **Level 1 (Annoying Neighbor):** Chú vàng đứng khiêu khích trên sân đấu.
   - **Level 2 (The Pole Vaulter):** Chú đu trên đỉnh cột cao cheo leo, nhắm chuẩn để xô đổ cột.
   - **Level 3 (The Acrobats - Human Pyramid):** 3 chú xếp chồng lên nhau thành tháp người kiểu xiếc; đấm chú dưới đáy làm đổ sập toàn bộ tháp.
   - **Level 4 (Doghouse Peek-a-boo):** Chú chui vào chuồng chó thò thụt như trò đập chuột (Whack-a-mole).
   - **Level 5 (Fired Boss):** Chú Boss ngồi trên ghế xoay văn phòng có giấy "YOU'RE FIRED" — đấm làm ghế xoay tít mù.
   - **Level 6 (Explosive Reaction):** Thùng thuốc nổ TNT — đấm vào phát nổ văng tất cả chú xung quanh.
   - **Level 7 (Playground Menace):** Các chú đu đưa trên dây xích trapeze.
   - **Level 8 (Mega Boss Uncle):** Chú khổng lồ với thanh máu cao, cần 3 cú đấm uy lực.
   - **Level 9+ (Vô hạn - Procedural Infinite Generator):** Tự động sinh màn chơi ngẫu nhiên tăng dần độ khó (Level 10 ... 500+ như trên App Store).

4. **Cửa hàng Găng tay & Nâng cấp (Glove Armory & Power Upgrades):**
   - **Classic Brawler:** Găng đỏ kinh điển.
   - **Iron Spikes:** Găng bọc gai kim loại tăng +35% lực đẩy.
   - **Golden Knockout:** Găng vàng 24K tăng +50% tiền thưởng vàng.
   - **Cyber Overdrive:** Găng neon phát sáng tăng +50% tốc độ đấm.
   - **Jaws of Justice:** Găng cá mập hung tợn.
   - **Inferno Punch:** Găng lửa rực cháy.
   - **Nâng cấp sức mạnh vĩnh viễn:** Punch Force (Lực đấm), Punch Speed (Tốc độ đấm), Elastic Reach (Độ vươn xa của tay).

5. **Âm thanh & Rung haptic tích hợp (Zero External Asset Dependency):**
   - Tự động tổng hợp âm thanh dạng sóng trực tiếp trong bộ nhớ bằng `AVAudioPlayer` (tiếng gió rít khi vung tay, tiếng đấm *"bộp"* đanh thép, tiếng lò xo *"boing"*, tiếng chú la hét vui nhộn, tiếng nổ thùng TNT, tiếng ting ting nhặt xu, nhạc kèn chiến thắng).
   - Không lo bị thiếu file âm thanh khi compile.
   - Rung phản hồi xúc giác (`UIImpactFeedbackGenerator`, `UINotificationFeedbackGenerator`).

---

## 📁 Cấu trúc thư mục mã nguồn

```
AnnoyingUnclePunch.xcodeproj/
├── project.pbxproj                     # File cấu hình Xcode tiêu chuẩn
└── project.xcworkspace/
AnnoyingUnclePunch/
├── App/
│   ├── AnnoyingUnclePunchApp.swift     # Điểm khởi chạy ứng dụng SwiftUI
│   └── Info.plist                      # Cấu hình bundle, quyền & orientation
├── Models/
│   ├── GameState.swift                 # Quản lý điểm, vàng, màn chơi, nâng cấp (UserDefaults)
│   ├── GloveSkin.swift                 # Danh mục skin găng tay & thông số
│   └── LevelData.swift                 # Dữ liệu 10 level mẫu + thuật toán sinh màn vô hạn
├── AudioAndHaptics/
│   ├── SoundManager.swift              # Bộ tổng hợp âm thanh procedural (WAV synthesis)
│   └── HapticFeedbackManager.swift     # Quản lý rung tactile feedback
├── GameEngine/
│   ├── GameEngine.swift                # Bộ điều khiển SceneKit 3D, camera, raycasting, va chạm
│   ├── PunchGloveNode.swift            # 3D găng tay lò xo telescopic, animation đấm & thụt lại
│   ├── RagdollCharacterNode.swift      # 3D nhân vật chú hoạt hình, khớp ragdoll, biểu cảm mặt
│   ├── LevelBuilder.swift              # Xây dựng môi trường 3D (sàn, phông nền, vị trí vật cản)
│   ├── PropsAndObstacles.swift         # Thùng TNT nổ, chuồng chó, ghế xoay văn phòng, cột cao
│   └── ParticleEffects.swift           # Chữ truyện tranh 3D (WHAM, POW), sao vàng, pháo hoa
├── Views/
│   ├── MainGameView.swift              # View chính ghép nối 3D & HUD
│   ├── GameSceneRepresentable.swift    # Cầu nối SCNView vào SwiftUI + xử lý chạm & kéo
│   ├── HUDView.swift                   # Giao diện trên cùng (Level, số chú, cúp, vàng, nút shop)
│   ├── LevelWinOverlayView.swift       # Hộp thoại chiến thắng (3 sao vàng, thưởng coin, nút Next)
│   ├── ShopView.swift                  # Giao diện cửa hàng nâng cấp & đổi găng tay
│   └── SettingsView.swift              # Bật/tắt âm thanh, rung, hướng dẫn, reset dữ liệu
└── Assets.xcassets/
    ├── AppIcon.appiconset
    └── AccentColor.colorset
```

---

## 🚀 Hướng dẫn mở và chạy trên Xcode

1. **Yêu cầu hệ thống:**
   - Máy tính Mac chạy macOS Monterey trở lên.
   - Xcode 14.0, 15.0 hoặc 16.0+.
   - iOS 16.0+ (hỗ trợ cả iPhone & iPad, Simulator và Thiết bị thật).

2. **Cách mở dự án:**
   - Mở Terminal hoặc Finder, nhấp đúp vào file:
     ```bash
     AnnoyingUnclePunch.xcodeproj
     ```
   - Hoặc gõ lệnh trong Terminal:
     ```bash
     open AnnoyingUnclePunch.xcodeproj
     ```

3. **Chọn thiết bị & Chạy (Build & Run):**
   - Trên thanh công cụ Xcode, chọn thiết bị mục tiêu (ví dụ: `iPhone 15 Pro` hoặc `iPad Pro`).
   - Nhấn tổ hợp phím **`Cmd + R`** (hoặc nút **Play ▶**) để biên dịch và chạy game ngay lập tức!

---

## 📦 Tự động Build file .IPA bằng GitHub Actions (Không cần máy Mac)

Dự án đã tích hợp sẵn GitHub Actions workflow tại [build-ipa.yml](file:///.github/workflows/build-ipa.yml):

1. Khi bạn đẩy code lên GitHub (`git push origin main`), GitHub Actions sẽ tự động khởi động máy ảo Mac (`macos-14`) và chạy `xcodebuild`.
2. Sau khi build xong (khoảng 1-2 phút), bạn vào tab **Actions** trên GitHub repo:
   - Nhấp vào workflow run mới nhất.
   - Kéo xuống mục **Artifacts** và tải về file **`AnnoyingUnclePunch-IPA`** (bên trong chứa file `AnnoyingUnclePunch.ipa`).
3. Cài đặt file `.ipa` lên iPhone / iPad:
   - Dùng **TrollStore** (nếu máy hỗ trợ).
   - Dùng **Sideloadly** hoặc **AltStore** trên máy tính Windows/Mac.
   - Dùng **Scarlet** hoặc chứng chỉ doanh nghiệp / cá nhân (ESign).
