import SwiftUI

struct CardRequestNotice: Identifiable, Equatable {
    let id = UUID()
    private let event: Event
    let date = Date()

    private enum Event: Equatable {
        case created(isVirtual: Bool)
        case registered
        case blocked(Bool)
        case deleted
        case limitUpdated
    }

    init(isVirtual: Bool) { event = .created(isVirtual: isVirtual) }
    init(isBlocked: Bool) { event = .blocked(isBlocked) }

    static var registered: CardRequestNotice { CardRequestNotice(event: .registered) }

    static var deleted: CardRequestNotice { CardRequestNotice(event: .deleted) }

    static var limitUpdated: CardRequestNotice { CardRequestNotice(event: .limitUpdated) }

    private init(event: Event) { self.event = event }

    var subtitle: String {
        switch event {
        case .created(let isVirtual):
            isVirtual ? "‘Criação de cartão virtual’" : "‘Solicitação de cartão físico’"
        case .registered: "‘Cadastro de cartão’"
        case .deleted: "‘Exclusão de cartão’"
        case .limitUpdated: "‘Limite de crédito’"
        default: "‘Bloqueio de cartão’"
        }
    }

    var message: String {
        switch event {
        case .created(let isVirtual):
            isVirtual ? "Cartão virtual criado com sucesso!" : "Cartão físico solicitado com sucesso!"
        case .registered:
            "Cartão cadastrado com sucesso!"
        case .blocked(let isBlocked):
            isBlocked ? "Cartão bloqueado com sucesso!" : "Cartão desbloqueado com sucesso!"
        case .deleted:
            "Cartão excluído com sucesso!"
        case .limitUpdated:
            "Alteração de limite de credito realizada!\nNovas possibilidades de comprar!"
        }
    }
}

struct CardRequestNoticeModifier: ViewModifier {
    @Binding var notice: CardRequestNotice?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .topTrailing) {
                if let notice {
                    CardRequestNoticeBanner(notice: notice) {
                        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) {
                            self.notice = nil
                        }
                    }
                    .frame(maxWidth: 370)
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .transition(reduceMotion ? .opacity : .move(edge: .trailing).combined(with: .opacity))
                    .zIndex(10)
                }
            }
            .animation(reduceMotion ? nil : .easeInOut(duration: 0.3), value: notice?.id)
            .task(id: notice?.id) {
                guard let id = notice?.id else { return }
                do {
                    try await Task.sleep(for: .seconds(6))
                    guard notice?.id == id else { return }
                    notice = nil
                } catch { }
            }
    }
}

private struct CardRequestNoticeBanner: View {
    let notice: CardRequestNotice
    let onDismiss: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 8) {
                Text(notice.date, format: .dateTime.day().month(.abbreviated).year().hour().minute().locale(Locale(identifier: "pt_BR")))
                    .font(.system(size: 12))
                    .foregroundStyle(Color(white: 0.65))
                Text(notice.message)
                    .font(.system(size: 15))
                    .foregroundStyle(Color(red: 0.23, green: 0.23, blue: 0.37))
                    .fixedSize(horizontal: false, vertical: true)
                Text(notice.subtitle)
                    .font(.system(size: 12))
                    .foregroundStyle(Color(white: 0.65))
            }
            Spacer(minLength: 0)
            Button(action: onDismiss) {
                Image(systemName: "chevron.up.circle")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(Color(red: 0.32, green: 0.75, blue: 0.08))
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Fechar notificação")
        }
        .padding(.horizontal, 22)
        .padding(.vertical, 18)
        .background(.white, in: RoundedRectangle(cornerRadius: 24))
        .overlay(alignment: .topTrailing) {
            Circle()
                .fill(Color(red: 1, green: 0.20, blue: 0.25))
                .frame(width: 9, height: 9)
                .offset(x: -14, y: -2)
                .accessibilityHidden(true)
        }
        .shadow(color: .black.opacity(0.13), radius: 14, y: 5)
        .accessibilityElement(children: .contain)
    }
}
