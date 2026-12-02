# frozen_string_literal: true

RSpec.describe PadCharacter::EmojiCodec do
  let(:paw) { "🐾" }

  describe "既存の String#to_pad（仕様が変わっていないこと）" do
    it "文字数と同じ数の🐾を返す" do
      expect("あいうえお".to_pad).to eq("🐾🐾🐾🐾🐾")
      expect("アa１阿".to_pad).to eq("🐾🐾🐾🐾")
      expect("abc".to_pad).to eq("🐾🐾🐾")
    end

    it "空文字は空文字のまま" do
      expect("".to_pad).to eq("")
    end
  end

  describe "変換表" do
    it "16種類で重複がない" do
      expect(described_class::TABLE.size).to eq(16)
      expect(described_class::TABLE.uniq.size).to eq(16)
    end

    it "🐾 が 0 に割り当てられている" do
      expect(described_class::TABLE[0]).to eq(paw)
    end

    it "全てコードポイント1個だけの絵文字である" do
      described_class::TABLE.each do |emoji|
        expect(emoji.codepoints.size).to eq(1), "#{emoji} は複数のコードポイントでできています"
      end
    end

    it "マーカーは変換表に含まれない" do
      expect(described_class::TABLE).not_to include(described_class::MARKER)
    end

    it "変更できない（freeze されている）" do
      expect(described_class::TABLE).to be_frozen
      expect(described_class::TABLE).to all(be_frozen)
    end
  end

  describe ".encode / .decode の往復" do
    {
      "ひらがな" => "あいうえお、こんにちは",
      "カタカナ" => "アイウエオ、コンニチハ",
      "半角カタカナ" => "ｱｲｳｴｵ",
      "アルファベット" => "The quick brown fox jumps over the lazy dog",
      "数字（半角・全角）" => "0123456789０１２３４５６７８９",
      "漢字" => "吾輩は猫である。名前はまだ無い。",
      "記号と空白・改行" => "!@\#$%^&*() \t\n「」・〜",
      "絵文字（🐾・ZWJ結合含む）" => "🐾👨‍👩‍👧❤️",
      "混在" => "Ruby で🐾を送ろう！",
      "空文字" => ""
    }.each do |label, text|
      it "#{label} を元に戻せる" do
        encoded = described_class.encode(text)
        expect(encoded).to start_with(described_class::MARKER)
        expect(described_class.decode(encoded)).to eq(text)
      end
    end

    it "1バイトが2つの絵文字になる" do
      expect(described_class.encode("a")).to eq("🦴🦊🐶") # "a" = 0x61
      expect(described_class.encode("あ")).to eq("🦴🐸🐭🐼🐶🐼🐱") # "あ" = E3 81 82
    end

    it "NUL 文字は 🐾🐾 になるが、マーカーがあるので to_pad の出力と区別できる" do
      encoded = described_class.encode("\u0000")
      expect(encoded).to eq("🦴🐾🐾")
      expect(described_class.detect(encoded)).to eq(:emoji_code)
      expect(described_class.detect("ab".to_pad)).to eq(:pad)
    end

    it "UTF-8 以外の文字コードの文字列も UTF-8 として扱う" do
      sjis = "こんにちは".encode(Encoding::Shift_JIS)
      expect(described_class.decode(described_class.encode(sjis))).to eq("こんにちは")
    end

    it "入力文字列を書き換えない" do
      text = +"あいう"
      described_class.encode(text)
      expect(text).to eq("あいう")
    end
  end

  describe ".detect" do
    it "encode の出力は :emoji_code" do
      expect(described_class.detect("あ".to_pad_emoji)).to eq(:emoji_code)
    end

    it "to_pad の出力は :pad" do
      expect(described_class.detect("あいう".to_pad)).to eq(:pad)
    end

    it "空文字をエンコードした結果（🦴 だけ）も :emoji_code" do
      expect(described_class.detect("".to_pad_emoji)).to eq(:emoji_code)
    end

    it "🦴 で始まっていても、元に戻せない文字列は :unknown" do
      expect(described_class.detect("🦴が好き")).to eq(:unknown)        # 変換表にない文字
      expect(described_class.detect("🦴🦊")).to eq(:unknown)            # 絵文字の数が奇数
      expect(described_class.detect("あ".to_pad_emoji[0..4])).to eq(:unknown) # UTF-8 として不正
    end

    it ".encoded? は decode で元に戻せるときだけ true" do
      expect(described_class.encoded?("あ".to_pad_emoji)).to be(true)
      expect(described_class.encoded?("🦴が好き")).to be(false)
      expect(described_class.encoded?(nil)).to be(false)
    end

    it "それ以外は :unknown" do
      expect(described_class.detect("ふつうの文")).to eq(:unknown)
      expect(described_class.detect("🐶🐱")).to eq(:unknown)
      expect(described_class.detect("")).to eq(:unknown)
      expect(described_class.detect(nil)).to eq(:unknown)
    end
  end

  describe "異常系" do
    it "to_pad の出力はデコードできない" do
      expect { described_class.decode("🐾🐾🐾") }
        .to raise_error(PadCharacter::Error, /to_pad の出力は元に戻せません/)
    end

    it "マーカーがない文字列はデコードできない" do
      expect { described_class.decode("🦊🐶") }.to raise_error(PadCharacter::Error, /先頭に/)
    end

    it "変換表にない文字が混じっているとエラー" do
      expect { described_class.decode("🦴🦊🐶a") }.to raise_error(PadCharacter::Error, /変換表にない文字/)
    end

    it "絵文字の数が奇数（途中で切れている）とエラー" do
      expect { described_class.decode("🦴🦊") }.to raise_error(PadCharacter::Error, /絵文字の数が不正/)
    end

    it "マルチバイト文字の途中で切れているとエラー" do
      truncated = "あ".to_pad_emoji[0..4] # E3 81 までで切る
      expect { described_class.decode(truncated) }.to raise_error(PadCharacter::Error, /正しい UTF-8 ではありません/)
    end

    it "String 以外を渡すとエラー" do
      expect { described_class.encode(nil) }.to raise_error(PadCharacter::Error)
      expect { described_class.decode(123) }.to raise_error(PadCharacter::Error)
    end

    it "不正なバイト列を含む文字列はエンコードできない" do
      broken = "\xFF\xFE".dup.force_encoding(Encoding::UTF_8)
      expect { described_class.encode(broken) }.to raise_error(PadCharacter::Error, /不正な文字コード/)
    end
  end

  describe "UTF-8 以外の文字コードの入力" do
    let(:encoded) { "こんにちは".to_pad_emoji }

    it "バイナリ（ASCII-8BIT）として受け取ったエンコード結果もデコードできる" do
      expect(described_class.decode(encoded.b)).to eq("こんにちは")
    end

    it "バイナリとして受け取った文字列も判定できる" do
      expect(described_class.detect(encoded.b)).to eq(:emoji_code)
      expect(described_class.detect("ab".to_pad.b)).to eq(:pad)
    end

    it "Shift_JIS の文字列を判定しても例外にならない" do
      expect(described_class.detect("こんにちは".encode(Encoding::Shift_JIS))).to eq(:unknown)
    end

    it "UTF-16 のエンコード結果もデコードできる" do
      expect(described_class.decode(encoded.encode(Encoding::UTF_16LE))).to eq("こんにちは")
    end

    it "不正なバイト列のバイナリをデコードすると PadCharacter::Error になる" do
      expect { described_class.decode("\xF0\x9F\xA6".b) }.to raise_error(PadCharacter::Error, /不正な文字コード/)
    end

    it "不正なバイト列のバイナリを判定しても例外にならない" do
      expect(described_class.detect("\xF0\x9F\xA6".b)).to eq(:unknown)
    end
  end

  describe "String への入口" do
    it "to_pad_emoji と from_pad_emoji で往復できる" do
      expect("こんにちは、Pad!".to_pad_emoji.from_pad_emoji).to eq("こんにちは、Pad!")
    end
  end
end
