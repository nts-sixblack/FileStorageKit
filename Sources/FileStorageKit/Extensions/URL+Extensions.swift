//
//  URL+Extensions.swift
//  FileStorageKit
//
//  Created by Thanh Sau on 16/3/25.
//

import Foundation
import UniformTypeIdentifiers

extension URL {
  public static var documentUrl: URL {
    let paths = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
    return paths[0]
  }

  public static var cacheUrl: URL {
    let paths = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)
    return paths[0]
  }

  public var filename: String {
    deletingPathExtension().lastPathComponent
  }

  public var nonExistsFile: URL {
    var url = appendingPathComponent(UUID().uuidString)
    while FileManager.default.fileExists(atPath: url.path) {
      url = appendingPathComponent(UUID().uuidString)
    }
    return url
  }

  public var isExists: Bool {
    FileManager.default.fileExists(atPath: path)
  }

  public var isDirectory: Bool {
    var isDirectory: ObjCBool = true
    let exists = FileManager.default.fileExists(atPath: path, isDirectory: &isDirectory)
    return exists && isDirectory.boolValue
  }

  public init?(string: String?) {
    if let string {
      self.init(string: string)
    } else {
      return nil
    }
  }

    public func nextFolder(name: String, strategy: NamingStrategy = .increment) -> URL {
        let validName = name.convertToValidFileName()
        var url = appendingPathComponent(validName, isDirectory: true)
        
        // Return immediately if it doesn't exist
        if !url.isExists { return url }
        
        var index = 0
        while url.isExists {
            index += 1
            let newName: String
            switch strategy {
            case .increment:
                newName = "\(validName)_(\(index))"
            case .timestamp:
                 let formatter = DateFormatter()
                 formatter.dateFormat = "yyyyMMddHHmmss"
                 newName = "\(validName)_\(formatter.string(from: Date()))_\(index)"
            case .custom(let generator):
                newName = generator(validName, index)
            }
            url = appendingPathComponent(newName, isDirectory: true)
        }
        return url
    }

    public func nextFile(name: String, type: UTType, strategy: NamingStrategy = .increment) -> URL {
        let validName = name.convertToValidFileName()
        var url = appendingPathComponent(validName, isDirectory: false).appendingPathExtension(for: type)
        
        // Return immediately if it doesn't exist
        if !url.isExists { return url }

        var index = 0
        while url.isExists {
            index += 1
            let newName: String
             switch strategy {
             case .increment:
                 newName = "\(validName)_(\(index))"
             case .timestamp:
                  let formatter = DateFormatter()
                  formatter.dateFormat = "yyyyMMddHHmmss"
                  newName = "\(validName)_\(formatter.string(from: Date()))_\(index)"
             case .custom(let generator):
                 newName = generator(validName, index)
             }
            url = appendingPathComponent(newName, isDirectory: false).appendingPathExtension(for: type)
        }
        return url
    }

  public var utType: UTType {
    if let typeIdentifier = try? resourceValues(forKeys: [.typeIdentifierKey]).typeIdentifier,
      let utType = UTType(typeIdentifier)
    {
      return utType
    }
    return .data  // Default type
  }

  // Marked internal or public depending on need. Keeping public for library usage.
  public func visibleContents() throws -> [URL] {
    try FileManager.default.contentsOfDirectory(
      at: self,
      includingPropertiesForKeys: nil,
      options: .skipsHiddenFiles
    )
  }
}

extension URL {
  /// Set custom attribute (key-value) for file
  public func setExtendedAttribute(value: Data, forKey key: String) throws {
    try withUnsafeFileSystemRepresentation { fileSystemPath in
      guard let path = fileSystemPath else {
        throw NSError(domain: NSPOSIXErrorDomain, code: Int(EFAULT))
      }
      let result = setxattr(path, key, (value as NSData).bytes, value.count, 0, 0)
      if result != 0 {
        throw NSError(domain: NSPOSIXErrorDomain, code: Int(errno))
      }
    }
  }

  /// Get custom attribute (key-value) of file
  public func extendedAttribute(forKey key: String) throws -> Data {
    try withUnsafeFileSystemRepresentation { fileSystemPath in
      guard let path = fileSystemPath else {
        throw NSError(domain: NSPOSIXErrorDomain, code: Int(EFAULT))
      }

      // Get value length
      let length = getxattr(path, key, nil, 0, 0, 0)
      if length < 0 {
        throw NSError(domain: NSPOSIXErrorDomain, code: Int(errno))
      }

      // Get actual data
      var data = Data(count: length)
      let result = data.withUnsafeMutableBytes { buffer in
        getxattr(path, key, buffer.baseAddress, length, 0, 0)
      }
      if result < 0 {
        throw NSError(domain: NSPOSIXErrorDomain, code: Int(errno))
      }

      return data
    }
  }

  /// Remove custom attribute
  public func removeExtendedAttribute(forKey key: String) throws {
    try withUnsafeFileSystemRepresentation { fileSystemPath in
      guard let path = fileSystemPath else {
        throw NSError(domain: NSPOSIXErrorDomain, code: Int(EFAULT))
      }
      let result = removexattr(path, key, 0)
      if result != 0 {
        throw NSError(domain: NSPOSIXErrorDomain, code: Int(errno))
      }
    }
  }
}
