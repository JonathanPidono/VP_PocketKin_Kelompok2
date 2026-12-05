sealed class ActionResult<T> {
  const ActionResult();

  bool get isSuccess => this is ActionSuccess<T>;
  bool get isRejected => this is ActionRejected<T>;
}

final class ActionSuccess<T> extends ActionResult<T> {
  const ActionSuccess([this.data]);

  final T? data;
}

final class ActionRejected<T> extends ActionResult<T> {
  const ActionRejected(this.message);

  final String message;
}