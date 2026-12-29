import 'package:flutter_test/flutter_test.dart';
import 'package:asmrapp/presentation/viewmodels/search_viewmodel.dart';

void main() {
  test('builds a stable include/exclude tag query in one batch', () {
    expect(
      SearchViewModel.buildSearchQuery('asmr', ['耳かき', '癒し'], ['合集']),
      'asmr \$tag:耳かき\$ \$tag:癒し\$ \$-tag:合集\$',
    );
  });
}
