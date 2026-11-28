import 'endereco.dart';

class Cliente {
  final int? id;
  final String nome;
  final String cpf;
  final String email;
  final String telefone;
  final Endereco? endereco;

  const Cliente({
    this.id,
    required this.nome,
    required this.cpf,
    required this.email,
    required this.telefone,
    this.endereco,
  });

  factory Cliente.fromJson(Map<String, dynamic> json, {int? id}) {
    return Cliente(
      id: id ?? (json['id'] as num?)?.toInt(),
      nome: json['nome'] ?? '',
      cpf: json['cpf'] ?? '',
      email: json['email'] ?? '',
      telefone: json['telefone'] ?? '',
      endereco: json['endereco'] is Map<String, dynamic>
          ? Endereco.fromJson(json['endereco'])
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'nome': nome,
        'cpf': cpf,
        'email': email,
        'telefone': telefone,
        'tipo': 'FISICA',
        'endereco': endereco?.toJson(),
      };

  Map<String, dynamic> toCacheJson() => {...toJson(), 'id': id};
}
