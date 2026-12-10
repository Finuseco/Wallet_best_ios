import Foundation

extension CashPayRepository {
    func forgotPinRequest(phone: String, channel: String) async -> Result<ForgotPinRequestResponse, Error> {
        do {
            return .success(try await api.forgotPinRequest(ForgotPinRequestDto(phone: phone, channel: channel)))
        } catch {
            return .failure(RepoError(message: userMessage(for: error, fallback: "Erreur réseau.")))
        }
    }

    func forgotPinVerify(userId: Int64, otp: String) async -> Result<ForgotPinVerifyResponse, Error> {
        do {
            return .success(try await api.forgotPinVerify(ForgotPinVerifyDto(userId: userId, otp: otp)))
        } catch {
            return .failure(RepoError(message: userMessage(for: error, fallback: "Code de vérification invalide ou expiré.")))
        }
    }

    func forgotPinReset(userId: Int64, otp: String, newPin: String, confirmPin: String) async -> Result<ForgotPinResetResponse, Error> {
        do {
            return .success(try await api.forgotPinReset(
                ForgotPinResetDto(userId: userId, otp: otp, newPin: newPin, confirmPin: confirmPin)))
        } catch {
            return .failure(RepoError(message: userMessage(for: error, fallback: "Échec de réinitialisation.")))
        }
    }
}
