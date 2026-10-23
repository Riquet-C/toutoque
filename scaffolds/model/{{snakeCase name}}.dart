import 'package:freezed_annotation/freezed_annotation.dart';

part '{{snakeCase name}}.freezed.dart';
part '{{snakeCase name}}.g.dart';

@freezed
class {{pascalCase Name}} with _${{pascalCase Name}} {
  const factory {{pascalCase Name}}({
    // define {{pascalCase Name}}'s properties here
    required String name,
}) = _{{pascalCase Name}};

  factory {{pascalCase Name}}.fromJson(Map<String, dynamic> json) => _${{pascalCase Name}}FromJson(json);
}

@freezed
class {{pascalCase Name}}sList with _${{pascalCase Name}}sList {
  factory {{pascalCase Name}}sList(List<{{pascalCase Name}}> data) = _{{pascalCase Name}}sList;

  factory {{pascalCase Name}}sList.fromJson(Map<String, dynamic> json) =>
      _${{pascalCase Name}}sListFromJson(json);
}
