part of 'learning_repository.dart';

class LearningScope extends StatelessWidget {
  const LearningScope({
    super.key,
    required this.repository,
    required this.child,
    this.openInLearn,
  });

  final LearningRepository repository;
  final Widget child;

  /// The shell owns the tab navigators. A contextual link can cross tabs
  /// without losing the source card's scroll position or navigation history.
  final ValueChanged<Widget>? openInLearn;

  static ValueChanged<Widget>? navigatorOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_LibraryView>()?.openInLearn;

  static LearningRepository? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_LibraryView>(
        aspect: _Watch.catalogue,
      )
      ?.repository;

  static LearningRepository catalogueOf(BuildContext context) =>
      maybeOf(context)!;

  static LearningRepository readerOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_LibraryView>(aspect: _Watch.reader)!
      .repository;

  // A covered library page gets the latest progress when its route becomes
  // current again. It needn't rebuild its rows on every step in the reader.
  static LearningRepository of(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_LibraryView>(
        aspect: ModalRoute.of(context) ?? _Watch.all,
      )!
      .repository;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: repository,
    child: child,
    builder: (context, child) => _LibraryView(
      repository: repository,
      openInLearn: openInLearn,
      child: child!,
    ),
  );
}

enum _Watch { catalogue, reader, all }

class _LibraryView extends InheritedModel<Object> {
  _LibraryView({
    required this.repository,
    required this.openInLearn,
    required super.child,
  }) : catalogue = (repository._catalogueVersion, repository.hydrated),
       reader = (
         repository._readerVersion,
         repository.progress.completed.length,
         repository.historyNotice,
       ),
       revision = repository._revision,
       delayed = repository.delayed;

  final LearningRepository repository;
  final ValueChanged<Widget>? openInLearn;
  final (int, bool) catalogue;
  final (int, int, String?) reader;
  final int revision;
  final bool delayed;

  @override
  bool updateShouldNotify(_LibraryView old) =>
      repository != old.repository ||
      catalogue != old.catalogue ||
      reader != old.reader ||
      revision != old.revision ||
      delayed != old.delayed;

  @override
  bool updateShouldNotifyDependent(_LibraryView old, Set<Object> aspects) =>
      repository != old.repository ||
      catalogue != old.catalogue ||
      (aspects.contains(_Watch.reader) && reader != old.reader) ||
      aspects.contains(_Watch.all) ||
      aspects.any((aspect) => aspect is ModalRoute && aspect.isCurrent);
}
