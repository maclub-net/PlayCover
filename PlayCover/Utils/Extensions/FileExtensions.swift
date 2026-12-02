//
//  FileExtensions.swift
//  PlayCover
//

import Foundation
import UniformTypeIdentifiers

extension FileManager {
    func delete(at url: URL) {
        if FileManager.default.fileExists(atPath: url.path) {
            do {
                try FileManager.default.removeItem(atPath: url.path)
            } catch {
                Log.shared.error(error)
            }
        }
    }

    /// Copies `source` to a temporary sibling of `destination` and then swaps
    /// it into place. An interrupted copy therefore cannot leave an existing
    /// framework installation broken.
    func replaceItemAtomically(at destination: URL, with source: URL) throws {
        let temp = destination.deletingLastPathComponent()
            .appendingPathComponent(".\(destination.lastPathComponent).tmp-\(UUID().uuidString)")
        try copyItem(at: source, to: temp)
        defer { try? removeItem(at: temp) }
        if fileExists(atPath: destination.path) {
            do {
                _ = try replaceItemAt(destination, withItemAt: temp)
            } catch {
                // Never delete the existing item before the replacement is in
                // place: move it aside, swap, and restore it if that fails.
                let backup = destination.deletingLastPathComponent()
                    .appendingPathComponent(".\(destination.lastPathComponent).bak-\(UUID().uuidString)")
                try moveItem(at: destination, to: backup)
                do {
                    try moveItem(at: temp, to: destination)
                    try? removeItem(at: backup)
                } catch {
                    try? moveItem(at: backup, to: destination)
                    throw error
                }
            }
        } else {
            try moveItem(at: temp, to: destination)
        }
    }

    func isSymbolicLink(at url: URL) -> Bool {
        do {
            let attributes = try self.attributesOfItem(atPath: url.path)
            if let type = attributes[.type] as? FileAttributeType,
               type == .typeSymbolicLink {
                return true
            }
            return false
        } catch {
            return false
        }
    }
}

extension NSOpenPanel {
    static func selectIPA(completion: @escaping (_ result: Result<URL, Error>) -> Void) {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = false
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowedContentTypes = [UTType(importedAs: "com.apple.itunes.ipa")]
        panel.canChooseFiles = true
        panel.begin { result in
            if result == .OK {
                if let url = panel.urls.first {
                    completion(.success(url))
                }
            }
        }
    }

    static func selectPNG(completion: @escaping (_ result: Result<URL, Error>) -> Void) {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = false
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowedContentTypes = [UTType.png]
        panel.canChooseFiles = true
        panel.begin { result in
            if result == .OK {
                if let url = panel.urls.first {
                    completion(.success(url))
                }
            }
        }
    }

    static func selectDylib(completion: @escaping (_ result: Result<URL, Error>) -> Void) {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = false
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowedContentTypes = [UTType(filenameExtension: "dylib") ?? .unixExecutable]
        panel.begin { result in
            if result == .OK {
                if let url = panel.urls.first {
                    completion(.success(url))
                }
            }
        }
    }
}
