import 'package:flutter_test/flutter_test.dart';
import 'package:main_app/utility/friendly_error.dart';

void main() {
  test('shows server Persian message, hides raw errors', () {
    expect(friendlyError(Exception('Failed (402): {"message":"سهمیه تمام شد.","statusCode":402}')),
        'سهمیه تمام شد.');
    expect(friendlyError(Exception('Failed (500): {"message":"Internal server error"}')),
        'مشکلی پیش آمد. دوباره تلاش کنید.');
    expect(friendlyError('ClientException with SocketException: x'),
        'اتصال اینترنت را بررسی کنید.');
    expect(friendlyError(Exception('محصول پیدا نشد.')), 'محصول پیدا نشد.');
  });
}
