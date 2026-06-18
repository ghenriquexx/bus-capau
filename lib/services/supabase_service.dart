import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
static final client = Supabase.instance.client;

static Future<Map<String, dynamic>?> obterLocalizacao() async {
try {
final response = await client
.from('localizacao_onibus')
.select()
.order('atualizado_em', ascending: false)
.limit(1);


  print("================================");
  print("RESPOSTA DO SUPABASE:");
  print(response);
  print("================================");

  if (response.isEmpty) {
    print("Tabela vazia!");
    return null;
  }

  return response.first;
} catch (e) {
  print("ERRO AO CONSULTAR SUPABASE:");
  print(e);
  return null;
}


}
}
