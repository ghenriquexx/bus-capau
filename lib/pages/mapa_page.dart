import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:geolocator/geolocator.dart'; 
import 'package:latlong2/latlong.dart';

import '../services/supabase_service.dart';

class MapaPage extends StatefulWidget {
  const MapaPage({super.key});

  @override
  State<MapaPage> createState() => _MapaPageState();
}

class _MapaPageState extends State<MapaPage> {
  final MapController mapController = MapController();

  LatLng posicaoOnibus = const LatLng(
    -8.094691,
    -41.164662,
  );

  LatLng? posicaoUsuario;

  Timer? timer;
  StreamSubscription<Position>? posicaoUsuarioStream;

  double tamanhoOnibus = 80;
  String painelAtivo = '';
  String rotaSelecionada = '06:00';

  final Map<String, List<String>> rotas = {
    '06:00': [
      'Quadra do São Francisco',
      'BR-407',
      'Posto Itamaraty',
      'Igreja Matriz',
      'IFPI Campus Paulistana',
    ],
    '06:40': [
      'Rodoviária',
      'Posto Sara',
      'Igreja São Judas',
      'Fórum',
      'IFPI Campus Paulistana',
    ],
    '12:00': [
      'IFPI Campus Paulistana',
      'Igreja Matriz',
      'Posto Itamaraty',
      'Quadra do São Francisco',
    ],
    '12:20': [
      'IFPI Campus Paulistana',
      'Rodoviária',
      'Posto Sara',
      'Alto Vistoso',
    ],
    '17:20': [
      'IFPI Campus Paulistana',
      'INSS',
      'Igreja Matriz',
      'Rodoviária',
    ],
    '18:10': [
      'IFPI Campus Paulistana',
      'Posto Lucas 2',
      'Posto Mateus',
      'Santo Antônio',
    ],
    '22:00': [
      'IFPI Campus Paulistana',
      'Centro',
      'Rodoviária',
      'Quadra do São Francisco',
    ],
  };

  final List<String> paradas = [
    'Alto Vistoso (Pousada)',
    'Distribuidora Meu Ovo',
    'Ferreira Materiais',
    'Fórum',
    'IFPI - Campus Paulistana',
    'INSS - Paulistana',
    'Igreja Matriz',
    'Igreja São Judas',
    'Posto Itamaraty',
    'Posto Lucas 2',
    'Posto Mateus',
    'Posto Rastro',
    'Posto Santa Rita 1',
    'Posto Santa Rita 2',
    'Posto Sara',
    'Quadra do São Francisco',
    'Rodoviária',
    'Santo Antônio',
  ];

  String pesquisaParada = '';

  @override
  void initState() {
    super.initState();

    carregarLocalizacao();
    ativarLocalizacaoUsuario(); 
    timer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => carregarLocalizacao(),
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    posicaoUsuarioStream?.cancel(); 
    super.dispose();
  }


  Future<void> ativarLocalizacaoUsuario() async {
    bool servicoAtivo;
    LocationPermission permissao;

    servicoAtivo = await Geolocator.isLocationServiceEnabled();
    if (!servicoAtivo) {
      debugPrint('Serviço de localização desativado.');
      return;
    }

    permissao = await Geolocator.checkPermission();
    if (permissao == LocationPermission.denied) {
      permissao = await Geolocator.requestPermission();
      if (permissao == LocationPermission.denied) {
        debugPrint('Permissão de localização negada pelo usuário.');
        return;
      }
    }
    
    if (permissao == LocationPermission.deniedForever) {
      debugPrint('Permissão negada permanentemente. É necessário ativar nas configurações.');
      return;
    }

    posicaoUsuarioStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5, 
      ),
    ).listen((Position position) {
      setState(() {
        posicaoUsuario = LatLng(position.latitude, position.longitude);
      });
    });
  }

  Future<void> carregarLocalizacao() async {
    final dados = await SupabaseService.obterLocalizacao();

    if (dados == null) return;

    final novaPosicao = LatLng(
      (dados['latitude'] as num).toDouble(),
      (dados['longitude'] as num).toDouble(),
    );

    setState(() {
      posicaoOnibus = novaPosicao;
    });
  }

  String calcularDistancia() {
    if (posicaoUsuario == null) return "Sem GPS"; 

    const Distance distanceAlgorithm = Distance();
    double metros = distanceAlgorithm.distance(posicaoUsuario!, posicaoOnibus);

    if (metros < 1000) {
      return "${metros.toStringAsFixed(0)} m";
    } else {
      double km = metros / 1000;
      return "${km.toStringAsFixed(2)} km";
    }
  }

  void centralizarOnibus() {
    mapController.move(
      posicaoOnibus,
      mapController.camera.zoom,
    );
  }

  void abrirPainel(String painel) {
    setState(() {
      painelAtivo =
          painelAtivo == painel ? '' : painel;
    });
  }

  List<String> get paradasFiltradas {
    if (pesquisaParada.isEmpty) {
      return paradas;
    }

    return paradas.where(
      (parada) {
        return parada.toLowerCase().contains(
              pesquisaParada.toLowerCase(),
            );
      },
    ).toList();
  }

  @override
  Widget build(BuildContext context) {
    final largura =
        MediaQuery.of(context).size.width;

    final altura =
        MediaQuery.of(context).size.height;

    return Scaffold(

      body: SafeArea(
        child: Stack(
          children: [FlutterMap(
  mapController: mapController,
  options: MapOptions(
    initialCenter: posicaoOnibus,
    initialZoom: 17,
    minZoom: 14, 
    maxZoom: 17, 
    onPositionChanged: (camera, hasGesture) {
      setState(() {
        
        tamanhoOnibus = camera.zoom * 4.5;

        if (tamanhoOnibus < 35) {
          tamanhoOnibus = 35;
        }

        if (tamanhoOnibus > 90) {
          tamanhoOnibus = 90;
        }
      });
    },
  ),
  
              children: [
                TileLayer(
                  urlTemplate:
                      'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}',
                ),
                TileLayer(
                  urlTemplate:
                      'https://services.arcgisonline.com/ArcGIS/rest/services/Reference/World_Boundaries_and_Places/MapServer/tile/{z}/{y}/{x}',
                ),
  
                MarkerLayer(
                  markers: [
                    Marker(
                      point: posicaoOnibus,
                      width: tamanhoOnibus,
                      height: tamanhoOnibus,
                      child: Image.asset(
                        'assets/Imagens/ImgBUS.png',
                        fit: BoxFit.contain,
                        errorBuilder:
                            (context, error, stackTrace) {
                          return const Icon(
                            Icons.directions_bus,
                            color: Colors.red,
                            size: 60,
                          );
                        },
                      ),
                    ),
                    
                    if (posicaoUsuario != null)
                      Marker(
                        point: posicaoUsuario!,
                        width: 45,
                        height: 45,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: 35,
                              height: 35,
                              decoration: BoxDecoration(
                                color: Colors.blue.withOpacity(0.3),
                                shape: BoxShape.circle,
                              ),
                            ),
                            Container(
                              width: 18,
                              height: 18,
                              decoration: const BoxDecoration(
                                color: Colors.blue,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black26,
                                    blurRadius: 4,
                                  )
                                ]
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
  
            Positioned(
              top: 18,
              left: 90,
              right: 15,
              child: Container(
                height: 58,
                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 18,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      BorderRadius.circular(30),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.directions_bus,
                      color: Color(0xFF006633),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'IFPI Bus - Monitoramento em Tempo Real',
                        overflow:
                            TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight:
                              FontWeight.w600,
                        ),
                      ),
                    ),
                    CircleAvatar(
                      radius: 6,
                      backgroundColor:
                          Colors.green,
                    ),
                  ],
                ),
              ),
            ),
  
            Positioned(
              top: 85,
              left: 90,
              right: 15,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF006633),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 4,
                    )
                  ]
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.compare_arrows, color: Colors.white, size: 20),
                    const SizedBox(width: 8),
                    const Text(
                      'Distância até você: ',
                      style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                    Text(
                      calcularDistancia(),
                      style: const TextStyle(color: Colors.yellow, fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
  
            Positioned(
              left: 10,
              top: 15,
              child: Container(
                width: 70,
                padding:
                    const EdgeInsets.symmetric(
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      BorderRadius.circular(14),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 6,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Image.asset(
                      'assets/Imagens/Logo IF.png',
                      height: 42,
                    ),
  
                    const SizedBox(height: 12),
  
                    _menuBotao(
                      icon: Icons.route,
                      ativo:
                          painelAtivo == 'rotas',
                      onTap: () =>
                          abrirPainel('rotas'),
                    ),
  
                    const SizedBox(height: 10),
  
                    _menuBotao(
                      icon: Icons.location_on,
                      ativo:
                          painelAtivo ==
                              'paradas',
                      onTap: () =>
                          abrirPainel(
                            'paradas',
                          ),
                    ),
  
                    const SizedBox(height: 10),
  
                    _menuBotao(
                      icon: Icons.people,
                      ativo:
                          painelAtivo ==
                              'creditos',
                      onTap: () =>
                          abrirPainel(
                            'creditos',
                          ),
                    ),
                  ],
                ),
              ),
            ),
  
            if (painelAtivo == 'rotas')
              Positioned(
                left: largura * 0.22,
                top: 95,
                child: Container(
                  width: largura * 0.70,
                  constraints: BoxConstraints(
                    maxWidth: 380,
                    maxHeight: altura * 0.60,
                  ),
                  padding:
                      const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.circular(18),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 10,
                      ),
                    ],
                  ),                child: Column(
                    mainAxisSize:
                        MainAxisSize.min,
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Rotas',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight:
                              BorderRadius == null ? FontWeight.normal : FontWeight.bold,
                          color:
                              Color(0xFF006633),
                        ),
                      ),
  
                      const SizedBox(height: 15),
  
                      DropdownButtonFormField<
                          String>(
                        value: rotaSelecionada,
                        decoration:
                            InputDecoration(
                          filled: true,
                          fillColor:
                              Colors.grey.shade100,
                          border:
                              OutlineInputBorder(
                            borderRadius:
                                BorderRadius
                                    .circular(
                              12,
                            ),
                          ),
                        ),
                        items: rotas.keys
                            .map(
                              (rota) =>
                                  DropdownMenuItem(
                                value: rota,
                                child: Text(
                                  rota,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value == null) {
                            return;
                          }
  
                          setState(() {
                            rotaSelecionada =
                                value;
                          });
                        },
                      ),
  
                      const SizedBox(height: 15),
  
                      Flexible(
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount:
                              rotas[
                                  rotaSelecionada]!
                                  .length,
                          itemBuilder:
                              (context, index) {
                            return Card(
                              elevation: 0,
                              color:
                                  Colors.green
                                      .shade50,
                              child: ListTile(
                                leading:
                                    CircleAvatar(
                                  backgroundColor:
                                      const Color(
                                    0xFF006633,
                                  ),
                                  child: Text(
                                    '${index + 1}',
                                    style:
                                        const TextStyle(
                                      color:
                                          Colors
                                              .white,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  rotas[
                                      rotaSelecionada]![index],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
  
                      const SizedBox(height: 12),
  
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style:
                              ElevatedButton.styleFrom(
                            backgroundColor:
                                const Color(
                              0xFF006633,
                            ),
                            foregroundColor:
                                Colors.white,
                          ),
                          onPressed: () {
                            setState(() {
                              painelAtivo = '';
                            });
                          },
                          icon: const Icon(
                            Icons.close,
                          ),
                          label: const Text(
                            'Fechar',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
  
            if (painelAtivo == 'paradas')
              Positioned(
                left: largura * 0.22,
                top: 95,
                child: Container(
                  width: largura * 0.70,
                  constraints: BoxConstraints(
                    maxWidth: 380,
                    maxHeight: altura * 0.65,
                  ),
                  padding:
                      const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.circular(18),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Paradas',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight:
                              FontWeight.bold,
                          color:
                              Color(0xFF006633),
                        ),
                      ),
  
                      const SizedBox(height: 12),
  
                      TextField(
                        decoration:
                            InputDecoration(
                          hintText:
                              'Pesquisar parada',
                          prefixIcon:
                              const Icon(
                            Icons.search,
                          ),
                          border:
                              OutlineInputBorder(
                            borderRadius:
                                BorderRadius
                                    .circular(
                              12,
                            ),
                          ),
                        ),
                        onChanged: (value) {
                          setState(() {
                            pesquisaParada =
                                value;
                          });
                        },
                      ),
  
                      const SizedBox(height: 12),                      Expanded(
                        child: ListView.builder(
                          itemCount:
                              paradasFiltradas.length,
                          itemBuilder:
                              (context, index) {
                            return ListTile(
                              leading: const Icon(
                                Icons.location_on,
                                color: Color(
                                  0xFF006633,
                                ),
                              ),
                              title: Text(
                                paradasFiltradas[
                                    index],
                              ),
                            );
                          },
                        ),
                      ),
  
                      const SizedBox(height: 12),
  
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style:
                              ElevatedButton.styleFrom(
                            backgroundColor:
                                const Color(
                              0xFF006633,
                            ),
                            foregroundColor:
                                Colors.white,
                          ),
                          onPressed: () {
                            setState(() {
                              painelAtivo = '';
                            });
                          },
                          icon: const Icon(
                            Icons.close,
                          ),
                          label: const Text(
                            'Fechar',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
  
            if (painelAtivo == 'creditos')
              Positioned(
                left: largura * 0.22,
                top: 95,
                child: Container(
                  width: largura * 0.70,
                  constraints: BoxConstraints(
                    maxWidth: 380,
                    maxHeight: altura * 0.45,
                  ),
                  padding:
                      const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.circular(18),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize:
                        MainAxisSize.min,
                    children: [
                      WidgetExpandedField(
                        child: SingleChildScrollView(
                          child: Column(
                            mainAxisSize:
                                MainAxisSize.min,
                            children: [
                              Image.asset(
                                'assets/Imagens/Logo IFCapau.png',
                                height: 70,
                              ),
  
                              const SizedBox(
                                height: 15,
                              ),
  
                              const Text(
                                'Créditos',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight:
                                      FontWeight.bold,
                                  color: Color(
                                    0xFF006633,
                                  ),
                                ),
                              ),
  
                              const SizedBox(
                                height: 18,
                              ),
  
                              const Text(
                                'Desenvolvedor',
                                style: TextStyle(
                                  fontWeight:
                                      FontWeight.bold,
                                ),
                              ),
  
                              const SizedBox(
                                height: 5,
                              ),
  
                              const Text(
                                'Gabriel Henrique',
                              ),
  
                              const SizedBox(
                                height: 18,
                              ),
  
                              const Text(
                                'Colaborador',
                                style: TextStyle(
                                  fontWeight:
                                      FontWeight.bold,
                                ),
                              ),
  
                              const SizedBox(
                                height: 5,
                              ),
  
                              const Text(
                                'Gabriel Victor',
                              ),                              const SizedBox(
                                height: 10,
                              ),
                            ],
                          ),
                        ),
                      ),
  
                      const SizedBox(height: 12),
  
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(
                              0xFF006633,
                            ),
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () {
                            setState(() {
                              painelAtivo = '';
                            });
                          },
                          icon: const Icon(
                            Icons.close,
                          ),
                          label: const Text(
                            'Fechar',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
  
            Positioned(
              right: 15,
              bottom: 30,
              child: FloatingActionButton(
                heroTag: 'centralizar',
                backgroundColor: const Color(
                  0xFF006633,
                ),
                onPressed: centralizarOnibus,
                child: const Icon(
                  Icons.my_location,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuBotao({
    required IconData icon,
    required bool ativo,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(
        12,
      ),
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: ativo
              ? const Color.fromARGB(
                  255,
                  134,
                  3,
                  3,
                )
              : const Color.fromARGB(
                  255,
                  1,
                  88,
                  13,
                ),
          borderRadius:
              BorderRadius.circular(
            12,
          ),
        ),
        child: Icon(
          icon,
          color: ativo ? Colors.white : Colors.black87,
        ),
      ),
    );
  }
}


class WidgetExpandedField extends StatelessWidget {
  final Widget child;
  const WidgetExpandedField({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Flexible(child: child);
  }
}