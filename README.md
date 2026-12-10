# CashPay All — iOS (SwiftUI)

Portage de l'application Android (Jetpack Compose, `/app`) vers iOS.

## Générer le projet Xcode (sur Mac)
```
brew install xcodegen
cd ios && xcodegen generate && open CashPayAll.xcodeproj
```

## Correspondance Android → iOS
| Android | iOS |
|---|---|
| `ui/theme/Color.kt`, `Type.kt` | `Theme/Theme.swift` |
| `ui/components/PinDots, OtpInputField, CustomKeypad` | `Components/` |
| `data/model/AuthModels.kt` | `Data/Models/AuthModels.swift` |
| `ApiClient.kt`, `CashPayApiService.kt` | `Data/Remote/ApiClient.swift` |
| BiometricPrompt + Android Keystore | `Data/Biometric/BiometricAuthService.swift` (Secure Enclave + Face ID) |
| Room (`data/local`) | à faire : SwiftData / Core Data |
| CameraX + ZXing | à faire : AVFoundation + CoreImage |
| `PdfReceiptGenerator` | à faire : PDFKit / UIGraphicsPDFRenderer |

## Fait
Thème, composants PIN/OTP/clavier, modèles et endpoints d'authentification.

## À faire
Autres modèles (Wallet, Transfers, Cards, Loans, Agent…), AuthViewModel, écrans
(Splash, Login, Register, OTP, PIN, Dashboard…), WebSocket de notifications, Keychain.
