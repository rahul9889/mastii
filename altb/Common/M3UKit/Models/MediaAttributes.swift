//
// M3UKit
//
// Copyright (c) 2022 Omar Albeik
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.

extension Playlist.Media {
  /// Object representing attributes for a media.
  public struct Attributes: Equatable, Hashable, Codable {
    /// Create a new attributes object.
    /// - Parameters:
    ///   - id: id.
    ///   - name: name.
    ///   - bandwidth: bandwidth.
    ///   - resoltion: resoltion.
    ///   - codac: codac.
    public init(
      id: String? = nil,
      bandwidth: String? = nil,
      resoltion: String? = nil,
      codac: String? = nil
//      name: String? = nil
    ) {
      self.id = id
      self.bandwidth = bandwidth
      self.resoltion = resoltion
      self.codac = codac
//		self.name = name
    }

    /// tvg-id.
    public var id: String?

    /// tvg-name.
//    public var name: String?

    /// tvg-country.
    public var bandwidth: String?

    /// tvg-language.
    public var resoltion: String?

    /// tvg-logo.
    public var codac: String?

  }
}
