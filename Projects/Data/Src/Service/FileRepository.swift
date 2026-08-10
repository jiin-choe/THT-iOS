//
//  FileRepository.swift
//  Data
//
//  Created by Kanghos on 7/3/24.
//

import Foundation

import Core

public final class FileRepository: FileRepositoryInterface {

  private let fileManager: FileManager
  private let userDomain: URL

  public init() {
    self.fileManager = FileManager.default
    self.userDomain = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
  }
  public func save(fileName: String, data: Data) -> String? {
    guard let url = resolvedURL(for: fileName) else { return nil }
    let directory = url.deletingLastPathComponent()

    do {
      if !fileManager.fileExists(atPath: directory.path()) {
        try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
      }
      try data.write(to: url, options: [.atomic, .completeFileProtection])
      var resourceValues = URLResourceValues()
      resourceValues.isExcludedFromBackup = true
      var protectedURL = url
      try protectedURL.setResourceValues(resourceValues)
      return url.lastPathComponent
    } catch {
      try? fileManager.removeItem(at: url)
      TFLogger.dataLogger.error("File save failed")
      return nil
    }
  }

  public func fetch(fileName: String) -> Data? {
    guard let url = resolvedURL(for: fileName) else { return nil }
    do {
      return try Data(contentsOf: url)
    } catch {
      TFLogger.dataLogger.error("File fetch failed")
      return nil
    }
  }
  
  public func delete(path: String) {
    guard let url = resolvedURL(for: path) else { return }
    do {
      if fileManager.fileExists(atPath: url.path()) {
        try fileManager.removeItem(at: url)
      }
    } catch {
      TFLogger.dataLogger.error("File delete failed")
    }
  }

  private func resolvedURL(for relativePath: String) -> URL? {
    guard relativePath.isEmpty == false, relativePath.hasPrefix("/") == false else { return nil }
    let root = userDomain.standardizedFileURL
    let candidate = root.appending(path: relativePath).standardizedFileURL
    guard candidate.path().hasPrefix(root.path() + "/") else { return nil }
    return candidate
  }
}
