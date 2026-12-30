import 'package:flutter_auth_template/core/l10n/build_context_extensions.dart';
import 'package:material_ui/material_ui.dart';

class const NoPostsView({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(child: Text(context.l10n.noPosts));
  }
}
