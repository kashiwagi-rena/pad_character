# frozen_string_literal: true

module PadCharacter
  # 文字列を動物絵文字に変換（エンコード）し、元に戻す（デコード）ためのモジュール。
  #
  # しくみ:
  #   文字列を UTF-8 のバイト列にし、1バイトを上位4ビット・下位4ビットに分けて
  #   それぞれを16種の動物絵文字（16進数の 0〜F）で表す。
  #   バイト単位で扱うので、ひらがな・カタカナ・英数字・漢字・記号まで全て可逆に変換できる。
  #
  # 区別のしかた:
  #   エンコード結果の先頭には必ず MARKER（🦴）を付ける。
  #   String#to_pad の出力は 🐾 だけで構成されるので、先頭に 🦴 が来ることはない。
  #   これで 🐾 を変換表に入れても、どちらの出力かを判別できる。
  #
  # 注意:
  #   これは「暗号化」ではなく「エンコード」。変換表は公開されているため誰でも解読できる。
  #   パスワードや個人情報などを隠す目的には使わないこと。
  module EmojiCodec
    # 先頭マーカー。TABLE とは重複させないこと。
    MARKER = "\u{1F9B4}" # 🦴

    # 16進数の 0〜F に対応する動物絵文字。
    # 解読時の区切りが曖昧にならないよう、全てコードポイント1個だけの絵文字に限定している
    # （異体字セレクタ U+FE0F、ZWJ 結合、肌色修飾つきの絵文字は使わない）。
    TABLE = [
      "\u{1F43E}", # 0 🐾
      "\u{1F436}", # 1 🐶
      "\u{1F431}", # 2 🐱
      "\u{1F42D}", # 3 🐭
      "\u{1F439}", # 4 🐹
      "\u{1F430}", # 5 🐰
      "\u{1F98A}", # 6 🦊
      "\u{1F43B}", # 7 🐻
      "\u{1F43C}", # 8 🐼
      "\u{1F428}", # 9 🐨
      "\u{1F42F}", # A 🐯
      "\u{1F981}", # B 🦁
      "\u{1F42E}", # C 🐮
      "\u{1F437}", # D 🐷
      "\u{1F438}", # E 🐸
      "\u{1F435}"  # F 🐵
    ].map(&:freeze).freeze

    # 絵文字 → 数値（0〜15）の逆引き表。読み込み時に1回だけ作る。
    REVERSE_TABLE = TABLE.each_with_index.to_h.freeze

    module_function

    # 文字列を動物絵文字列に変換する。
    #
    #   PadCharacter::EmojiCodec.encode("a") # => "🦴🦊🐶"
    def encode(str)
      raise Error, "String を渡してください（#{str.class} が渡されました）" unless str.is_a?(String)

      utf8 = to_utf8(str)
      body = utf8.each_byte.map { |byte| TABLE[byte >> 4] + TABLE[byte & 0x0F] }.join
      MARKER + body
    end

    # encode で作った動物絵文字列を元の文字列に戻す。
    #
    #   PadCharacter::EmojiCodec.decode("🦴🦊🐶") # => "a"
    def decode(emoji_str)
      raise Error, "String を渡してください（#{emoji_str.class} が渡されました）" unless emoji_str.is_a?(String)

      utf8 = to_utf8(emoji_str)
      unless utf8.start_with?(MARKER)
        raise Error, "to_pad の出力は元に戻せません" if pad?(utf8)

        raise Error, "先頭に #{MARKER} がないため、EmojiCodec でエンコードされた文字列ではありません"
      end

      nibbles = utf8.each_char.drop(1).map do |char|
        REVERSE_TABLE.fetch(char) { raise Error, "変換表にない文字が含まれています: #{char.inspect}" }
      end
      raise Error, "絵文字の数が不正です（途中で切れている可能性があります）" if nibbles.size.odd?

      bytes = nibbles.each_slice(2).map { |high, low| (high << 4) | low }
      result = bytes.pack("C*").force_encoding(Encoding::UTF_8)
      raise Error, "復元結果が正しい UTF-8 ではありません（改ざんや欠損の可能性があります）" unless result.valid_encoding?

      result
    end

    # decode で元に戻せる文字列かを返す。
    # 先頭の MARKER だけでなく中身まで検証するため、"🦴が好き" のような文字列は false になる。
    # 判定に失敗しても例外にはせず false を返す。
    def encoded?(str)
      decode(str)
      true
    rescue Error
      false
    end

    # String#to_pad の出力（🐾 だけで構成された空でない文字列）かを返す。
    # 文字コードの都合で判定できない入力は例外にせず false を返す。
    def pad?(str)
      utf8 = utf8_or_nil(str)
      !utf8.nil? && !utf8.empty? && utf8.each_char.all? { |char| char == TABLE[0] }
    end

    # 文字列の種類を判定する。
    #   :emoji_code … EmojiCodec.encode の出力（decode で元に戻せる）
    #   :pad        … String#to_pad の出力（元に戻せない）
    #   :unknown    … どちらでもない
    def detect(str)
      return :emoji_code if encoded?(str)
      return :pad if pad?(str)

      :unknown
    end

    # 入力を正しい UTF-8 の文字列にする。できなければ PadCharacter::Error を投げる。
    def to_utf8(str)
      utf8_or_nil(str) || raise(Error, "不正な文字コードを含む文字列、または UTF-8 に変換できない文字列です")
    end

    # 入力を正しい UTF-8 の文字列にする。できなければ nil を返す（例外を外に漏らさない）。
    #   UTF-8       … そのまま使う
    #   ASCII-8BIT  … ファイルや通信から読んだバイト列とみなし、UTF-8 として解釈し直す
    #   それ以外    … UTF-8 に変換する（Shift_JIS、UTF-16 など）
    def utf8_or_nil(str)
      return nil unless str.is_a?(String)

      utf8 =
        case str.encoding
        when Encoding::UTF_8 then str
        when Encoding::BINARY then str.dup.force_encoding(Encoding::UTF_8)
        else str.encode(Encoding::UTF_8)
        end
      utf8.valid_encoding? ? utf8 : nil
    rescue EncodingError
      nil
    end
    private_class_method :to_utf8, :utf8_or_nil
  end
end
