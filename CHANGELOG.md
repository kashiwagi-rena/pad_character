## [Unreleased]

## [0.2.0] - 2026-12-02

- 文字列を動物絵文字に変換する `String#to_pad_emoji` と、元に戻す `String#from_pad_emoji` を追加
- `PadCharacter::EmojiCodec`（`encode` / `decode` / `detect`）を追加
- 既存の `String#to_pad` の仕様は変更なし
- 対応する Ruby を 3.3 以上に変更（開発用は 4.0.10）。3.2 以前はサポート終了済みのため
- GitHub Actions で Ruby 3.3 / 3.4 / 4.0 のテストを実行するように

## [0.1.0] - 2022-12-05

- Initial release
