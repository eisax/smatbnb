class MCPBootstrap {
  MCPBootstrap._();

  static bool _initialized = false;
  static String? llmId;

  static Future<void> ensureInitialized() async {
    if (_initialized) return;
    _initialized = true;
  }

  static Future<String> ensureLlm() async {
    await ensureInitialized();
    llmId ??= '';
    return llmId!;
  }
}

