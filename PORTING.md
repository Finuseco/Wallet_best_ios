# Portage Android -> iOS (Wallet Best)

Source : Finuseco/Wallet_best (111 fichiers Kotlin, ~57 000 lignes). Règle : AUCUNE fonctionnalité abandonnée,
même design (couleurs, boutons, structure), rendu à la iOS (SwiftUI). Compilation : GitHub Actions (macos-15), IPA non signé en artefact.

Légende : [x] fait (base héritée de Wallet_ios, à re-vérifier multi-devises) · [ ] à faire

## Socle
- [x] Thème, PinDots, OtpInputField, CustomKeypad, FloatingCapsuleBottomBar, ToofanComponents
- [x] ApiClient + endpoints, modèles Auth/Withdrawal/Loan/Exchange/Agent/Cards/Deposit/Notification/Shopping/PublicProfile
- [x] Session, WebSocket notifications, biométrie, PDF reçu, QR
- [ ] Multi-devises (Currencies, devise nationale, commissions par devise, pas de taux fictif)
- [ ] PinKeypadField (clavier PIN en bottom sheet au toucher)
- [ ] Notifications : reconnexion WS, rafraîchissement en arrière-plan, notifications locales

## Parcours
- [x] Splash, Login, OTP (SMS/WhatsApp), PIN, PIN oublié, sélecteur pays (à aligner : Email, indicatif réel)
- [ ] Inscription (RegisterAccountScreen) + OTP Email + certificat PDF
- [ ] Dashboard complet (cartes solde, actions rapides, agent banner, contacts, historique)
- [ ] Dépôt (DepositDialog, WebView), Retrait (WithdrawalDialog + workflow)
- [ ] Échange (ExchangeDialog), Envoi/Réception BTC, USDT, dépôts USDT
- [ ] Transferts internationaux (InternationalClaimsScreen)
- [ ] Prêts (LoansDialog, LoansScreen), Parrainage (ReferralDialog)
- [ ] Analytics (AnalyticsAppScreen), Factures publiques, Reçus
- [ ] Abonnement TV, Starlink, Express Mobile Money
- [ ] Agent : activation, services, boutique/shopping, clients, onboarding client, MoMo externe
- [ ] Scan/Paiement QR (PayScan, QrScanner, caméra), CPK reader, ScanPurchase
- [ ] Profil / installation / guide
- [ ] Widget notifications (WidgetKit), NFC/POS (limité sur iPhone)

## Règle de rôle (Agent global)
`role` == `agent` **ou** `globalagent` (insensible à la casse) ouvre l'espace agent (même fonctions que Android : dépôts, retraits, commissions). Un Agent global n'a aucun abonnement ni renouvellement. À appliquer dès que le tableau de bord iOS est branché sur le vrai profil.
