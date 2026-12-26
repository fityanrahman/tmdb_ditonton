import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:ditonton_core/common/failure.dart';
import 'package:ditonton_tv_series/domain/entities/tv_series_list/tv_series.dart';
import 'package:ditonton_tv_series/presentation/cubit/popular_tv_series_cubit.dart';
import 'package:ditonton_tv_series/presentation/pages/popular_tv_series_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../dummy_data/tv_series_dummy_objects.dart';
import '../../helpers/test_helper_tv.mocks.dart';

void main() {
  late MockGetPopularTvSeries mockGetPopularTvSeries;

  setUp(() {
    mockGetPopularTvSeries = MockGetPopularTvSeries();
  });

  Widget _makeTestableWidget() {
    return BlocProvider<PopularTvSeriesCubit>(
      create: (_) => PopularTvSeriesCubit(mockGetPopularTvSeries),
      child: MaterialApp(
        home: PopularTvSeriesPage(),
      ),
    );
  }

  testWidgets('Page should display center progress bar when loading',
      (WidgetTester tester) async {
    when(mockGetPopularTvSeries.execute()).thenAnswer(
      (_) => Completer<Either<Failure, List<TvSeries>>>().future,
    );

    await tester.pumpWidget(_makeTestableWidget());
    await tester.pump();

    expect(find.byType(Center), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('Page should display ListView when data is loaded',
      (WidgetTester tester) async {
    when(mockGetPopularTvSeries.execute())
        .thenAnswer((_) async => Right(testTvSeriesList));

    await tester.pumpWidget(_makeTestableWidget());
    await tester.pump();
    await tester.pump();

    expect(find.byType(ListView), findsOneWidget);
  });

  testWidgets('Page should display text with message when Error',
      (WidgetTester tester) async {
    when(mockGetPopularTvSeries.execute())
        .thenAnswer((_) async => Left(ServerFailure('Error message')));

    await tester.pumpWidget(_makeTestableWidget());
    await tester.pump();
    await tester.pump();

    expect(find.byKey(Key('error_message')), findsOneWidget);
    expect(find.text('Error message'), findsOneWidget);
  });
}
