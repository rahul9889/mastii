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

final class MediaAttributesParser: Parser {
  typealias Attributes = Playlist.Media.Attributes

  func parse(_ input: String) throws -> Attributes {
    var attributes = Attributes()
    if let id = idRegex.firstMatch(in: input) {
      attributes.id = id
    }
//    if let name = nameRegex.firstMatch(in: input) {
//      let show = try seasonEpisodeParser.parse(name)
//      attributes.name = show.name
//    }
    if let bandwidth = bandwidthRegex.firstMatch(in: input) {
      attributes.bandwidth = bandwidth
    }
    if let resoltion = resoltionRegex.firstMatch(in: input) {
		attributes.resoltion = resoltion
    }
    if let codac = codacRegex.firstMatch(in: input) {
      attributes.codac = codac
    }
    return attributes
  }

  let seasonEpisodeParser = SeasonEpisodeParser()
  let idRegex: RegularExpression = #"PROGRAM-ID=(.?|.+?),"#
  let bandwidthRegex: RegularExpression = #"BANDWIDTH=(.?|.+?),"#
  let resoltionRegex: RegularExpression = #"RESOLUTION=(.*?)(?<!\\),"#
  let codacRegex: RegularExpression = #"CODECS=\"(.?|.+?)\""#
  let nameRegex: RegularExpression = #"tvg-logo=(.?|.+?),"#
}
