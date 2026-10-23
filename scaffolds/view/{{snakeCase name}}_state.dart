import 'package:freezed_annotation/freezed_annotation.dart';

part '{{snakeCase name}}_state.freezed.dart';

@freezed
class {{Name}}State with _${{Name}}State {
  // TODO : replace dynamic by proper type
  const factory {{Name}}State.data(List<dynamic> data) = _Data;
  const factory {{Name}}State.dataLoading() = _Loading;
  const factory {{Name}}State.error(String error) = _Error;
}
