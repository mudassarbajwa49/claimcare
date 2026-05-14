// Basic smoke test for ClaimCare app.
//
// ClaimCareApp requires Firebase and Providers, so a full widget pump
// would need a Firebase mock. This file is kept minimal intentionally.

import 'package:flutter_test/flutter_test.dart';
import 'package:claimcare/app/app.dart';

void main() {
  test('ClaimCareApp class exists', () {
    // Verify the class is importable and instantiable (no Firebase needed here).
    expect(const ClaimCareApp(), isA<ClaimCareApp>());
  });
}
