import 'package:dio/dio.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bmg_mobile_user_app/core/api_client.dart';
import 'package:bmg_mobile_user_app/core/api_endpoints.dart';
import 'package:bmg_mobile_user_app/core/api_exceptions.dart';
import 'package:bmg_mobile_user_app/models/ticket_model.dart';
import 'package:bmg_mobile_user_app/services/ticket_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Dio dio;
  late DioAdapter dioAdapter;
  late TicketService ticketService;

  setUp(() {
    ApiClient.reset();
    dio = Dio(BaseOptions(baseUrl: 'https://backend.bmgtelecom.com/api'));
    dioAdapter = DioAdapter(dio: dio);
    final apiClient = ApiClient(dio: dio, useAuthInterceptor: false);
    ticketService = TicketService(apiClient: apiClient);
  });

  tearDown(() {
    ApiClient.reset();
  });

  test('TicketModel fromJson and toJson', () {
    final json = {
      'id': 'abc123',
      'category': 'Connection issue',
      'description': 'My wifi is slow',
      'status': 'open',
      'assignedTo': null,
      'createdAt': '2025-01-01T12:00:00.000Z',
      'updatedAt': '2025-01-02T12:00:00.000Z',
    };

    final ticket = TicketModel.fromJson(json);

    expect(ticket.id, 'abc123');
    expect(ticket.subject, 'Connection issue');
    expect(ticket.description, 'My wifi is slow');
    expect(ticket.status, 'open');
    expect(
      ticket.createdAt?.toUtc().toIso8601String(),
      '2025-01-01T12:00:00.000Z',
    );

    final roundtrip = ticket.toJson();
    expect(roundtrip['subject'], 'Connection issue');
    expect(roundtrip['status'], 'open');
  });

  test('createTicket success', () async {
    final responseData = {
      '_id': 'ticket-1',
      'title': 'Change Wifi Password',
      'description': 'Need password changed',
      'type': 'request',
      'status': 'open',
    };

    dioAdapter.onPost(
      ApiEndpoints.tickets,
      (server) => server.reply(201, responseData),
      data: {
        'categoryId': '69cab2522eda95e6cf259554',
        'description': 'Need password changed',
      },
    );

    final ticket = await ticketService.createTicket(
      requestType: 'Change Wifi Password',
      ticketType: 'request',
      description: 'Need password changed',
    );

    expect(ticket.id, 'ticket-1');
    expect(ticket.subject, 'Change Wifi Password');
    expect(ticket.type, 'request');
  });

  test('createTicket complaint resolves subcategoryId when missing', () async {
    final responseData = {
      '_id': 'ticket-2',
      'title': 'Billing Issue',
      'description': 'Invoice Issue',
      'type': 'complaint',
      'status': 'open',
    };

    dioAdapter.onPost(
      ApiEndpoints.tickets,
      (server) => server.reply(201, responseData),
      data: {
        'categoryId': '69cab2522eda95e6cf25955f',
        'description': 'Invoice Issue',
      },
    );

    final ticket = await ticketService.createTicket(
      requestType: 'Billing Issue',
      ticketType: 'complaint',
      description: 'Invoice Issue',
      category: 'Billing Issue',
      subCategory: 'Invoice Issue',
    );

    expect(ticket.id, 'ticket-2');
    expect(ticket.type, 'complaint');
  });

  test('createTicket 400 throws ApiException', () async {
    dioAdapter.onPost(
      ApiEndpoints.tickets,
      (server) => server.reply(400, {'message': 'Invalid request'}),
      data: {
        'title': 'short',
        'description': 'x',
        'type': 'request',
        'subject': 'short',
        'ticketType': 'request',
        'category': 'short',
        'categoryId': '69cab2522eda95e6cf259550',
        'subCategory': 'x',
        'subcategoryId': '',
        'details': 'x',
        'priority': 'normal',
        'source': 'mobile_app',
      },
    );

    expect(
      () => ticketService.createTicket(
        requestType: 'short',
        ticketType: 'request',
        description: 'x',
      ),
      throwsA(isA<ApiException>()),
    );
  });

  test('getMyTickets returns list', () async {
    final listData = {
      'data': [
        {
          '_id': 't1',
          'title': 't1',
          'description': 'd1',
          'type': 'request',
          'status': 'open',
        },
        {
          '_id': 't2',
          'title': 't2',
          'description': 'd2',
          'type': 'complaint',
          'status': 'closed',
        },
      ],
    };

    dioAdapter.onGet(
      ApiEndpoints.myTickets,
      (server) => server.reply(200, listData),
    );

    final tickets = await ticketService.getMyTickets();

    expect(tickets.length, 2);
    expect(tickets[0].id, 't1');
    expect(tickets[1].type, 'complaint');
  });

  test('getTicketStatus returns ticket object', () async {
    final responseData = {
      'data': {
        '_id': 't1',
        'title': 't1',
        'description': 'd1',
        'type': 'request',
        'status': 'open',
      },
    };

    dioAdapter.onGet(
      ApiEndpoints.ticketStatus('t1'),
      (server) => server.reply(200, responseData),
    );

    final status = await ticketService.getTicketStatus('t1');
    expect(status.id, 't1');
    expect(status.status, 'open');
  });
}
