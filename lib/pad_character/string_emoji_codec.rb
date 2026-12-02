# frozen_string_literal: true

require_relative "emoji_codec"

# String への入口。処理の本体は PadCharacter::EmojiCodec に置き、ここでは呼び出すだけにする。
# （既存の String#to_pad には手を加えない）
class String
  # "あ".to_pad_emoji # => "🦴🐸🐭🐼🐶🐼🐱"
  def to_pad_emoji
    PadCharacter::EmojiCodec.encode(self)
  end

  # "🦴🐸🐭🐼🐶🐼🐱".from_pad_emoji # => "あ"
  def from_pad_emoji
    PadCharacter::EmojiCodec.decode(self)
  end
end
