import 'package:flutter_app_template/core/extensions/string_extension.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('isEmailは文字列全体がメールアドレスの場合のみtrueになること', () {
    expect('sample@sample.com'.isEmail, isTrue);
    expect('first.last+tag@sub.sample.co.jp'.isEmail, isTrue);
    expect('連絡先 sample@sample.com です'.isEmail, isFalse);
    expect('sample@sample.com, other@sample.com'.isEmail, isFalse);
  });

  test('isUrlは文字列全体がURLの場合のみtrueになること', () {
    expect('https://example.com/path?q=1'.isUrl, isTrue);
    expect('https://example.com:8080/a~b+c#d'.isUrl, isTrue);
    expect('詳細は https://example.com です'.isUrl, isFalse);
    expect('javascript:alert(1)//https://example.com'.isUrl, isFalse);
  });

  test('isIdは文字列全体がIDの場合のみtrueになること', () {
    expect('abc-123_X'.isId, isTrue);
    expect('あいうabc'.isId, isFalse);
  });

  test('isNewLineは空文字でも例外にならないこと', () {
    expect(''.isNewLine(), isFalse);
    expect('a\n'.isNewLine(), isTrue);
    expect('a'.isNewLine(), isFalse);
  });
}
