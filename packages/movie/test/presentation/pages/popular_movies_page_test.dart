import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:ditonton_core/common/failure.dart';
import 'package:ditonton_movie/domain/entities/movie.dart';
import 'package:ditonton_movie/presentation/cubit/popular_movies_cubit.dart';
import 'package:ditonton_movie/presentation/pages/popular_movies_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../../dummy_data/dummy_objects.dart';
import '../../helpers/test_helper.mocks.dart';

void main() {
  late MockGetPopularMovies mockGetPopularMovies;

  setUp(() {
    mockGetPopularMovies = MockGetPopularMovies();
  });

  Widget _makeTestableWidget() {
    return BlocProvider<PopularMoviesCubit>(
      create: (_) => PopularMoviesCubit(mockGetPopularMovies),
      child: MaterialApp(
        home: PopularMoviesPage(),
      ),
    );
  }

  testWidgets('Page should display center progress bar when loading',
      (WidgetTester tester) async {
    when(mockGetPopularMovies.execute()).thenAnswer(
      (_) => Completer<Either<Failure, List<Movie>>>().future,
    );

    await tester.pumpWidget(_makeTestableWidget());
    await tester.pump();

    expect(find.byType(Center), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('Page should display ListView when data is loaded',
      (WidgetTester tester) async {
    when(mockGetPopularMovies.execute())
        .thenAnswer((_) async => Right(testMovieList));

    await tester.pumpWidget(_makeTestableWidget());
    await tester.pump();
    await tester.pump();

    expect(find.byType(ListView), findsOneWidget);
  });

  testWidgets('Page should display text with message when Error',
      (WidgetTester tester) async {
    when(mockGetPopularMovies.execute())
        .thenAnswer((_) async => Left(ServerFailure('Error message')));

    await tester.pumpWidget(_makeTestableWidget());
    await tester.pump();
    await tester.pump();

    expect(find.byKey(Key('error_message')), findsOneWidget);
    expect(find.text('Error message'), findsOneWidget);
  });
}
