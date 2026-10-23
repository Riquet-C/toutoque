import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '{{snakeCase name}}_model.dart';
import '{{snakeCase name}}_state.dart';

class {{Name}}View extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch({{camelCase Name}}ModelProvider);
    return Scaffold(
      body: SafeArea(
        child: state.when(
            data: ({{camelCase Name}}) => Container(child: Text('Todo: implement view')),
            dataLoading: () => const Center(
                  child: CircularProgressIndicator(),
                ),
            error: (error) => Center(child: Text(error))),
      ),
    );
  }
}
