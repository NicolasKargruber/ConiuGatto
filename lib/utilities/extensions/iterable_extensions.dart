extension Randomize<E> on Iterable<E> {
  List<E> toShuffled() => [...this]..shuffle();
}
