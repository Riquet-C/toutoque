import 'package:freezed_annotation/freezed_annotation.dart';

part 'validation_error.freezed.dart';
part 'validation_error.g.dart';

@freezed
abstract class ValidationError with _$ValidationError {
  const factory ValidationError({
    required List<String> loc,
    required String msg,
  }) = _ValidationError;

  factory ValidationError.fromJson(Map<String, dynamic> json) =>
      _$ValidationErrorFromJson(json);
}

@freezed
abstract class ValidationErrorList with _$ValidationErrorList {
  factory ValidationErrorList(List<ValidationError> data) =
      _ValidationErrorList;

  factory ValidationErrorList.fromJson(Map<String, dynamic> json) =>
      _$ValidationErrorListFromJson(json);
}
