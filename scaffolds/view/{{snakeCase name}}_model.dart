import '{{snakeCase name}}_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class {{Name}}Model extends StateNotifier<{{Name}}State> {
{{Name}}Model({required this.api}) : super({{Name}}State.dataLoading()) {
    init();
  }

  final Api api;

  void init() async {
    try {
      // show up loading state
      state = {{Name}}State.dataLoading();

      // load data and update state when loaded
      final data = []; // await api.getSomeData()

      state = {{Name}}State.data(data);
    } catch (error) {
      print(error);
      state = {{Name}}State.error(error.toString());
    }
  }
}


final {{camelCase Name}}ModelProvider =
StateNotifierProvider<{{Name}}Model, {{Name}}State>(
(ref) => {{Name}}Model(api: ref.read(ApiProvider)));
