import 'package:ajyal/core/api/api_client.dart';
import 'package:ajyal/core/api/api_exception.dart';
import 'package:ajyal/core/api/paginated.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

DioException _badResponse(int status, Object? body) {
  final options = RequestOptions(path: '/x');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response(requestOptions: options, statusCode: status, data: body),
  );
}

void main() {
  group('Paginated.fromJson', () {
    test('reads items and meta from the list envelope', () {
      final page = Paginated.fromJson({
        'success': true,
        'data': [
          {'id': 'a'},
          {'id': 'b'},
        ],
        'meta': {'page': 2, 'limit': 10, 'total': 57, 'totalPages': 6},
      }, (j) => j['id'] as String);

      expect(page.items, ['a', 'b']);
      expect(page.page, 2);
      expect(page.total, 57);
      expect(page.totalPages, 6);
      expect(page.hasNext, isTrue);
      expect(page.hasPrevious, isTrue);
    });

    test('tolerates a missing meta and empty data', () {
      final page = Paginated.fromJson({'data': []}, (j) => j);
      expect(page.isEmpty, isTrue);
      expect(page.page, 1);
      expect(page.totalPages, 1);
    });
  });

  group('ApiClient helpers', () {
    test('unwrap returns the data field of the envelope', () {
      final r = Response(
        requestOptions: RequestOptions(path: '/'),
        data: {
          'success': true,
          'data': {'id': 1},
        },
      );
      expect(ApiClient.unwrap(r), {'id': 1});
    });

    test('cleanQuery drops empty values', () {
      expect(ApiClient.cleanQuery({'a': 1, 'b': '', 'c': null, 'd': 'x'}), {
        'a': 1,
        'd': 'x',
      });
    });
  });

  group('ApiException.from', () {
    test('joins validation errors from the error envelope', () {
      final e = ApiException.from(
        _badResponse(400, {
          'success': false,
          'statusCode': 400,
          'message': 'Validation failed',
          'errors': ['email must be an email', 'name is required'],
        }),
      );
      expect(e.statusCode, 400);
      expect(e.errors, hasLength(2));
      expect(e.message, 'email must be an email\nname is required');
    });

    test('uses the server message when there are no field errors', () {
      final e = ApiException.from(
        _badResponse(409, {'message': 'Organization has initiatives'}),
      );
      expect(e.isConflict, isTrue);
      expect(e.message, 'Organization has initiatives');
    });

    test('accepts NestJS list messages', () {
      final e = ApiException.from(
        _badResponse(400, {
          'message': ['a', 'b'],
        }),
      );
      expect(e.message, 'a\nb');
    });

    test('maps status codes without a body', () {
      expect(ApiException.from(_badResponse(401, null)).isUnauthorized, isTrue);
      expect(ApiException.from(_badResponse(403, null)).isForbidden, isTrue);
      expect(ApiException.from(_badResponse(500, '')).statusCode, 500);
    });

    test('network failures have no status code', () {
      final e = ApiException.from(
        DioException(
          requestOptions: RequestOptions(path: '/'),
          type: DioExceptionType.connectionError,
        ),
      );
      expect(e.isNetwork, isTrue);
    });
  });
}
