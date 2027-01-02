import AppleArchive
import CryptoKit
import Foundation
import Security
import System

extension Shortcut {
    /// What a signed file holds. It is an archive that opens with the key of whoever signed it.
    static func contents(ofSigned file: URL) throws -> Data {
        let folder = URL.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        try ArchiveByteStream.withFileStream(path: FilePath(file.path(percentEncoded: false)), mode: .readOnly, options: [], permissions: []) { signed in
            guard let context = ArchiveEncryptionContext(from: signed) else { throw CocoaError(.fileReadCorruptFile) }
            try context.setSigningPublicKey(signer(in: context.authData ?? Data()))
            guard let archive = ArchiveByteStream.decryptionStream(readingFrom: signed, encryptionContext: context) else { throw CocoaError(.fileReadCorruptFile) }
            defer { try? archive.close() }
            try ArchiveStream.withDecodeStream(readingFrom: archive) { entries in
                try ArchiveStream.withExtractStream(extractingTo: FilePath(folder.path(percentEncoded: false))) { unpacked in
                    _ = try ArchiveStream.process(readingFrom: entries, writingTo: unpacked)
                }
            }
        }
        return try Data(contentsOf: folder.appending(path: "Shortcut.wflow"))
    }

    /// The first certificate is the signer's own. The others are Apple's.
    private static func signer(in certificates: Data) throws -> P256.Signing.PublicKey {
        let list = try PropertyListSerialization.propertyList(from: certificates, format: nil) as? [String: [Data]]
        guard let own = list?["SigningCertificateChain"]?.first,
              let key = SecCertificateCreateWithData(nil, own as CFData).flatMap(SecCertificateCopyKey),
              let bytes = SecKeyCopyExternalRepresentation(key, nil)
        else { throw CocoaError(.fileReadCorruptFile) }
        return try P256.Signing.PublicKey(x963Representation: bytes as Data)
    }
}
