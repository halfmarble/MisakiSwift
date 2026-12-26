import Testing
@testable import MisakiSwift

let texts: [(originalText: String, britishPhonetization: String, americanPhoneitization: String)] = [
  ("[Misaki](/misˈɑki/) is a G2P engine designed for [Kokoro](/kˈOkəɹO/) models.",
   "misˈɑki ɪz ɐ ʤˈiːtəpˈiː ˈɛnʤɪn dɪzˈInd fɔː kˈOkəɹO mˈɒdᵊlz.",
   "misˈɑki ɪz ɐ ʤˈitəpˈi ˈɛnʤən dəzˈInd fɔɹ kˈOkəɹO mˈɑdᵊlz."),
  ("“To James Mortimer, M.R.C.S., from his friends of the C.C.H.,” was engraved upon it, with the date “1884.”",
   "“tə ʤˈAmz mˈɔːtɪmə, ˌɛmˌɑːsˌiːˈɛs, fɹɒm hɪz fɹˈɛndz ɒv ðə sˌiːsˌiːˈAʧ,” wɒz ɪnɡɹˈAvd əpˈɒn ɪt, wɪð ðə dˈAt “ˌAtˈiːn ˈAti fˈɔː.”",
   "“tə ʤˈAmz mˈɔɹTəməɹ, ˌɛmˌɑɹsˌiˈɛs, fɹʌm hɪz fɹˈɛndz ʌv ðə sˌisˌiˈAʧ,” wʌz ɪnɡɹˈAvd əpˈɑn ɪt, wɪð ðə dˈAt “ˌAtˈin ˈATi fˈɔɹ.”")
]

@Test func testStrings_BritishPhonetization() async throws {
  let englishG2P = EnglishG2P(british: true)
  
  for pair in texts {
    #expect(englishG2P.phonemize(text: pair.0).0 == pair.1)
  }
}

@Test func testStrings_AmericanPhonetization() async throws {
  let englishG2P = EnglishG2P(british: false)

  for pair in texts {
    #expect(englishG2P.phonemize(text: pair.0).0 == pair.2)
  }
}

// Retokenize Currency Index Fix Tests
@Test func testRetokenize_CurrencyWithFollowingTokens() async throws {
  let englishG2P = EnglishG2P(british: true)
  let (result, _) = englishG2P.phonemize(text: "$50 is the price for this item")
  #expect(!result.isEmpty)
  #expect(result.contains("dˈɒlə"))  // "dollar" phoneme should be present
}

// Currency appearing mid-sentence with multiple tokens before and after
@Test func testRetokenize_CurrencyInMiddleOfSentence() async throws {
  let englishG2P = EnglishG2P(british: false)
  let (result, _) = englishG2P.phonemize(text: "The total cost was $100 and we paid it yesterday")
  #expect(!result.isEmpty)
  #expect(result.contains("dˈɑləɹz"))  // American "dollar" phoneme
}

// Multiple currency symbols trigger the currency code path multiple times
@Test func testRetokenize_MultipleCurrenciesInText() async throws {
  let englishG2P = EnglishG2P(british: true)
  let (result, _) = englishG2P.phonemize(text: "I exchanged $200 for €150 at the bank today")
  #expect(!result.isEmpty)
  #expect(result.contains("dˈɒlə"))    // "dollar" phoneme
  #expect(result.contains("jˈʊəɹQz"))  // "euro" phoneme
}

// A hyphen inside a compound does not pause, and matches Python Misaki
@Test func testHyphen_InsideCompound() async throws {
  let englishG2P = EnglishG2P(british: false)
  #expect(englishG2P.phonemize(text: "memory-bound").0 == "mˈɛməɹibˌWnd")
  #expect(englishG2P.phonemize(text: "long-term").0 == "lˈɔŋtˌɜɹm")
  #expect(englishG2P.phonemize(text: "re-entry").0 == "ɹiˈɛntɹi")
}

// A hyphen used as a dash keeps its pause
@Test func testHyphen_UsedAsDash() async throws {
  let englishG2P = EnglishG2P(british: false)
  #expect(englishG2P.phonemize(text: "wait - then go").0.contains("—"))
  #expect(englishG2P.phonemize(text: "wait -then go").0.contains("—"))
}

// Temporary: print what the real tagger gives, to compare with Python Misaki
@Test func testHyphen_PrintSamples() async throws {
  let englishG2P = EnglishG2P(british: false)
  for text in ["memory-bound", "well-known", "pre-fill", "on-device", "real-time", "twenty-one", "forty-one", "self-compassion", "senior-most", "four-limbed", "state-of-the-art", "long-term", "co-op", "re-entry", "30-year", "10-20", "a story - the end", "we can do it — later", "wait -then go", "wait--then go"] {
    print("SAMPLE|\(text)|\(englishG2P.phonemize(text: text).0)|")
  }
}
