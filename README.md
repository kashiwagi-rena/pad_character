# PadCharacter

Welcome to PadCharacter!
 Character is a gem that converts alphabets to PadCharacter.PadCharacter is a character for animals composed of :feet:
 Now you might be able to communicate with animals, too!

## Installation

Install the gem and add to the application's Gemfile by executing:

    $ bundle add pad_character

If bundler is not being used to manage dependencies, install the gem by executing:

    $ gem install pad_character

## Usage

Using the to_pad method on a string returns a string converted to PadCharacter according to the number of characters
Conversion is possible regardless of language, number, etc.

```
"あいうえお".to_pad
=> '🐾🐾🐾🐾🐾'

"アa１阿".to_pad
=> '🐾🐾🐾🐾'
```

### 動物絵文字への変換と復元（v0.2.0〜）

`to_pad_emoji` で文字列を動物絵文字に変換し、`from_pad_emoji` で元に戻せます。
ひらがな・カタカナ・アルファベット・数字・漢字・記号・絵文字まで、どんな文字列でも元に戻せます。

```
"あ".to_pad_emoji
=> "🦴🐸🐭🐼🐶🐼🐱"

"🦴🐸🐭🐼🐶🐼🐱".from_pad_emoji
=> "あ"
```

文字列を UTF-8 のバイト列にし、1バイトを2つの動物絵文字（16進数の1桁ずつ）で表します。
日本語は1文字が3バイトなので、絵文字6個になります。

| 値 | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | A | B | C | D | E | F |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 絵文字 | 🐾 | 🐶 | 🐱 | 🐭 | 🐹 | 🐰 | 🦊 | 🐻 | 🐼 | 🐨 | 🐯 | 🦁 | 🐮 | 🐷 | 🐸 | 🐵 |

変換結果の先頭には必ず 🦴 が付きます。`to_pad` の出力（🐾 だけ）とはこれで区別できます。

```
PadCharacter::EmojiCodec.detect("あ".to_pad_emoji) # => :emoji_code（元に戻せる）
PadCharacter::EmojiCodec.detect("あ".to_pad)       # => :pad（元に戻せない）
PadCharacter::EmojiCodec.detect("こんにちは")      # => :unknown
PadCharacter::EmojiCodec.detect("🦴が好き")        # => :unknown（🦴 で始まっていても元に戻せない）
```

`detect` は先頭の 🦴 だけでなく中身まで確認し、実際に元に戻せるときだけ `:emoji_code` を返します。

変換表にない文字が混じっている、途中で切れているなど、元に戻せない文字列を `from_pad_emoji` に渡すと `PadCharacter::Error` が発生します。

> **注意:** これは暗号化ではありません。変換表は公開されているので、誰でも元に戻せます。
> パスワードや個人情報などを隠す目的には使わないでください。

## Development

After checking out the repo, run `bin/setup` to install dependencies. Then, run `rake spec` to run the tests. You can also run `bin/console` for an interactive prompt that will allow you to experiment.

To install this gem onto your local machine, run `bundle exec rake install`. To release a new version, update the version number in `version.rb`, and then run `bundle exec rake release`, which will create a git tag for the version, push git commits and the created tag, and push the `.gem` file to [rubygems.org](https://rubygems.org).

## Contributing

Bug reports and pull requests are welcome on GitHub at https://github.com/[USERNAME]/pad_character. This project is intended to be a safe, welcoming space for collaboration, and contributors are expected to adhere to the [code of conduct](https://github.com/[USERNAME]/pad_character/blob/master/CODE_OF_CONDUCT.md).

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).

## Code of Conduct

Everyone interacting in the PadCharacter project's codebases, issue trackers, chat rooms and mailing lists is expected to follow the [code of conduct](https://github.com/[USERNAME]/pad_character/blob/master/CODE_OF_CONDUCT.md).
