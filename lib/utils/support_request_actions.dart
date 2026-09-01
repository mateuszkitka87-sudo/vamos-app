import 'package:vamos_app/data/help_request_store.dart';

/// Shared Support Request acceptance (Home + Details).
bool acceptSupportRequest(String? supportRequestId, {String helperName = 'Ty'}) {
  if (supportRequestId == null || supportRequestId.isEmpty) {
    return false;
  }
  HelpRequestStore.shared.accept(supportRequestId, helperName: helperName);
  return true;
}
