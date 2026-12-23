// ios/PetHomepage/Features/Medications/LogDoseView.swift
import SwiftUI

/// Two-step "log a dose" sheet: a form to adjust the time + note (with a live next-reminder
/// preview), then a confirmation screen showing the logged dose and the new next reminder.
struct LogDoseView: View {
    @State private var model: LogDoseViewModel
    @Environment(\.dismiss) private var dismiss

    init(medication: Medication, logStore: LogStore, reminderScheduler: MedicationReminderScheduler) {
        _model = State(initialValue: LogDoseViewModel(
            medication: medication,
            logStore: logStore,
            reminderScheduler: reminderScheduler
        ))
    }

    var body: some View {
        NavigationStack {
            Group {
                if model.isConfirmed { confirmation } else { logForm }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Notebook.surface)
            .tint(Notebook.accentInk)
            .toolbar(.hidden, for: .navigationBar)
        }
        .presentationDragIndicator(.hidden)
    }

    private var logForm: some View {
        VStack(spacing: 0) {
            SheetHeader(title: "Log a dose", systemImage: "checkmark.circle.fill", onCancel: { dismiss() })
            List {
                NotebookSection("When") {
                    DatePicker("Given", selection: $model.givenAt)
                }
                NotebookSection("Note") {
                    TextField("e.g. with food, half dose", text: $model.note, axis: .vertical)
                }
                NotebookSection {
                    LabeledContent("Next reminder") {
                        Text(model.nextReminder(), format: .dateTime.month().day().hour().minute())
                            .foregroundStyle(Notebook.accentInk)
                            .fontWeight(.semibold)
                    }
                } footer: {
                    Text("Logging this dose moves the next reminder to follow the \(model.frequency.label.lowercased()) schedule.")
                }
                NotebookSection {
                    Button {
                        Task { await model.confirm() }
                    } label: {
                        Text("Log dose")
                    }
                    .buttonStyle(NotebookPillStyle(expands: true))
                    .listRowBackground(Color.clear)
                }
            }
            .notebookList()
        }
    }

    private var confirmation: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 64))
                .foregroundStyle(Notebook.ok)
            Text("Dose logged")
                .font(.dm(26, .bold, relativeTo: .title))
                .foregroundStyle(Notebook.text)
            Text(model.givenAt, format: .dateTime.weekday().month().day().hour().minute())
                .font(.dm(14, relativeTo: .subheadline))
                .foregroundStyle(Notebook.muted)

            if let next = model.confirmedNextReminder {
                VStack(spacing: 5) {
                    NotebookSectionLabel("Next reminder")
                    Text(next, format: .dateTime.weekday().month().day().hour().minute())
                        .font(.dm(20, .bold, relativeTo: .title3))
                        .foregroundStyle(Notebook.accentInk)
                }
                .padding(20)
                .frame(maxWidth: .infinity)
                .notebookOutline(RoundedRectangle(cornerRadius: Notebook.cardRadius), fill: Notebook.card)
                .padding(.horizontal, 24)
                .padding(.top, 6)
            }

            Text("\(model.doseCount) dose\(model.doseCount == 1 ? "" : "s") logged")
                .font(.dm(13, relativeTo: .footnote))
                .foregroundStyle(Notebook.muted)
            Spacer()
            Button { dismiss() } label: {
                Text("Done")
            }
            .buttonStyle(NotebookPillStyle(expands: true))
            .padding(.horizontal, 24)
            .padding(.bottom, 20)
        }
    }
}
