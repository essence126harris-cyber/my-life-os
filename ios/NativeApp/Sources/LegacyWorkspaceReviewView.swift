import MyLifeOSNative
import SwiftUI
import UniformTypeIdentifiers

/// Imports a user-selected legacy workspace JSON into an in-memory review only.
/// This screen never writes to the native store or the legacy backend.
struct LegacyWorkspaceReviewView: View {
    @State private var isImporterPresented = false
    @State private var payload: MyLifeOSWorkspacePayload?
    @State private var review: MyLifeOSWorkspaceImportReview?
    @State private var errorMessage: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("DATA PRESERVATION")
                        .font(.caption.weight(.semibold))
                        .tracking(2)
                        .foregroundStyle(Color(red: 0.73, green: 0.56, blue: 0.37))
                    Text("Legacy workspace review")
                        .font(.system(size: 34, weight: .regular, design: .serif))
                        .foregroundStyle(Color(red: 0.94, green: 0.89, blue: 0.82))
                    Text("Inspect the exact JSON fields and collection sizes before any native import. Nothing is saved or uploaded from this screen.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Button { isImporterPresented = true } label: {
                    Label(payload == nil ? "Choose workspace JSON" : "Choose another JSON file", systemImage: "doc.text.magnifyingglass")
                        .font(.headline)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(16)
                        .background(Color(red: 0.145, green: 0.116, blue: 0.112), in: RoundedRectangle(cornerRadius: 14))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("legacyReview.chooseFile")

                if let errorMessage {
                    Label(errorMessage, systemImage: "exclamationmark.triangle")
                        .foregroundStyle(.orange)
                        .font(.subheadline)
                }

                if let payload, let review {
                    HStack(spacing: 12) {
                        metric("FIELDS", value: "\(review.fields.count)")
                        metric("COLLECTION ITEMS", value: "\(review.totalCollectionRecords)")
                        metric("UNRECOGNIZED", value: "\(review.unrecognizedKeys.count)")
                    }

                    sectionTitle("Exact field inventory", subtitle: "Every key in the selected file is listed, including fields this native build does not yet interpret.")
                    ForEach(review.fields, id: \.key) { field in
                        VStack(alignment: .leading, spacing: 5) {
                            HStack(alignment: .firstTextBaseline) {
                                Text(field.key)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(Color(red: 0.94, green: 0.89, blue: 0.82))
                                Spacer()
                                Text(field.kind.uppercased())
                                    .font(.caption2.weight(.semibold))
                                    .foregroundStyle(field.isSourceAudited ? Color(red: 0.73, green: 0.56, blue: 0.37) : .orange)
                            }
                            Text("Native area · " + field.nativeArea)
                                .font(.caption.weight(.medium))
                                .foregroundStyle(field.isSourceAudited ? Color(red: 0.73, green: 0.56, blue: 0.37) : .orange)
                            Text(field.preview)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(2)
                            if let count = field.itemCount {
                                Text("\(count) \(field.kind == "Array" ? "items" : "properties")")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(red: 0.105, green: 0.087, blue: 0.086), in: RoundedRectangle(cornerRadius: 10))
                    }

                    if !review.missingAuditedKeys.isEmpty {
                        warningSection("Fields absent from this file", values: review.missingAuditedKeys)
                    }
                    if !review.unrecognizedKeys.isEmpty {
                        warningSection("Unrecognized fields — retained verbatim", values: review.unrecognizedKeys)
                    }

                    sectionTitle("Collection counts", subtitle: "Counts reflect arrays only. Scalar settings are listed separately above.")
                    ForEach(review.areas, id: \.key) { area in
                        HStack {
                            Text(area.key).foregroundStyle(.primary)
                            Spacer()
                            Text(area.isPresent ? "\(area.recordCount) records" : "Not present")
                                .font(.caption)
                                .foregroundStyle(area.isPresent ? .secondary : .orange)
                        }
                        .font(.subheadline)
                        .padding(.vertical, 5)
                    }

                    Label("Read-only review complete. The original payload remains unchanged; native import and cloud writes are not enabled here.", systemImage: "lock.shield")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .padding(14)
                        .background(Color(red: 0.145, green: 0.116, blue: 0.112), in: RoundedRectangle(cornerRadius: 12))
                        .accessibilityIdentifier("legacyReview.readOnlyNotice")
                    Text("Source payload keys: \(payload.fields.keys.count). No fields have been discarded or normalized.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    VStack(spacing: 10) {
                        Image(systemName: "doc.text.magnifyingglass")
                            .font(.system(size: 30))
                            .foregroundStyle(.secondary)
                        Text("No workspace selected")
                            .font(.headline)
                            .foregroundStyle(Color(red: 0.94, green: 0.89, blue: 0.82))
                        Text("Choose a JSON export of the existing My Life OS workspace to see every field and record count. This review does not modify the file.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 40)
                }
            }
            .padding(24)
            .frame(maxWidth: 900, alignment: .leading)
            .frame(maxWidth: .infinity, alignment: .topLeading)
        }
        .background(Color(red: 0.055, green: 0.047, blue: 0.050))
        .navigationTitle("Import review")
        .fileImporter(isPresented: $isImporterPresented, allowedContentTypes: [.json], allowsMultipleSelection: false) { result in
            load(result)
        }
    }

    private func metric(_ title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title).font(.caption2.weight(.semibold)).foregroundStyle(.secondary)
            Text(value).font(.title2.weight(.medium)).foregroundStyle(Color(red: 0.94, green: 0.89, blue: 0.82))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color(red: 0.105, green: 0.087, blue: 0.086), in: RoundedRectangle(cornerRadius: 12))
    }

    private func sectionTitle(_ title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.headline).foregroundStyle(Color(red: 0.94, green: 0.89, blue: 0.82))
            Text(subtitle).font(.caption).foregroundStyle(.secondary)
        }
        .padding(.top, 6)
    }

    private func warningSection(_ title: String, values: Set<String>) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.headline).foregroundStyle(.orange)
            Text(values.sorted().joined(separator: ", "))
                .font(.caption)
                .foregroundStyle(.secondary)
                .textSelection(.enabled)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.orange.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
    }

    private func load(_ result: Result<[URL], Error>) {
        do {
            guard let url = try result.get().first else { return }
            let hasAccess = url.startAccessingSecurityScopedResource()
            defer { if hasAccess { url.stopAccessingSecurityScopedResource() } }
            let data = try Data(contentsOf: url)
            let decoded = try JSONDecoder().decode(MyLifeOSWorkspacePayload.self, from: data)
            payload = decoded
            review = MyLifeOSWorkspaceImportReview(payload: decoded)
            errorMessage = nil
        } catch {
            payload = nil
            review = nil
            errorMessage = "The selected file could not be read as a My Life OS workspace JSON."
        }
    }
}
