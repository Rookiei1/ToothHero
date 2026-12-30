import SwiftUI

/// App Store Kids Category compliant Parental Gate.
/// Guards all purchases, restore actions, and external web links behind a simple adult multiplication prompt.
struct ParentalGateView: View {
    let onUnlocked: () -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var factorA: Int
    @State private var factorB: Int
    @State private var answerText: String = ""
    @State private var showWrongHint: Bool = false

    init(onUnlocked: @escaping () -> Void) {
        self.onUnlocked = onUnlocked
        _factorA = State(initialValue: Int.random(in: 6...9))
        _factorB = State(initialValue: Int.random(in: 4...9))
    }

    private var expectedAnswer: Int { factorA * factorB }

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Image(systemName: "lock.shield.fill")
                    .font(.system(size: 46))
                    .foregroundStyle(Color(red: 0.14, green: 0.58, blue: 0.84))
                    .padding(.top, 12)

                Text(L10n.tr("gate.title"))
                    .font(.title3.bold())

                Text(L10n.tr("gate.subtitle"))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 12)

                Text("\(factorA) × \(factorB) = ?")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .padding(.vertical, 6)

                TextField(L10n.tr("gate.answer_placeholder"), text: $answerText)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.center)
                    .font(.title2.bold())
                    .padding(12)
                    .frame(width: 150)
                    .background(Color(red: 0.94, green: 0.97, blue: 1.0), in: RoundedRectangle(cornerRadius: 14))

                if showWrongHint {
                    Text(L10n.tr("gate.wrong_answer"))
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.red)
                }

                Button {
                    verifyAnswer()
                } label: {
                    Text(L10n.tr("gate.continue"))
                        .font(.headline.bold())
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color(red: 0.14, green: 0.58, blue: 0.84), in: RoundedRectangle(cornerRadius: 16))
                }
                .padding(.horizontal, 24)

                Spacer()
            }
            .padding(20)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L10n.tr("common.cancel")) { dismiss() }
                }
            }
        }
        .presentationDetents([.medium])
    }

    private func verifyAnswer() {
        let trimmed = answerText.trimmingCharacters(in: .whitespacesAndNewlines)
        if Int(trimmed) == expectedAnswer {
            dismiss()
            onUnlocked()
        } else {
            showWrongHint = true
            answerText = ""
            factorA = Int.random(in: 6...9)
            factorB = Int.random(in: 4...9)
        }
    }
}
