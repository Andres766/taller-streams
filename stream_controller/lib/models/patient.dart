class Patient {
  final String id;
  final String name;
  final int age;
  final String room;
  final String diagnosis;
  final String bloodType;
  final String imageUrl;

  const Patient({
    required this.id,
    required this.name,
    required this.age,
    required this.room,
    required this.diagnosis,
    required this.bloodType,
    required this.imageUrl,
  });
}

const demoPatients = <Patient>[
  Patient(
    id: 'P-001',
    name: 'María Fernanda López',
    age: 58,
    room: 'UCI-101',
    diagnosis: 'Postoperatorio cardiaco',
    bloodType: 'O+',
    imageUrl: 'https://images.unsplash.com/photo-1551836022-d5d88e9218df?w=200&h=200&fit=crop',
  ),
  Patient(
    id: 'P-002',
    name: 'Carlos Andrés Ramírez',
    age: 42,
    room: 'UCI-102',
    diagnosis: 'Neumonía severa',
    bloodType: 'A-',
    imageUrl: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=200&h=200&fit=crop',
  ),
  Patient(
    id: 'P-003',
    name: 'Lucía Patricia Gómez',
    age: 71,
    room: 'UCI-103',
    diagnosis: 'Hipertensión descompensada',
    bloodType: 'B+',
    imageUrl: 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=200&h=200&fit=crop',
  ),
  Patient(
    id: 'P-004',
    name: 'Esteban Morales Vargas',
    age: 35,
    room: 'UCI-104',
    diagnosis: 'Trauma craneoencefálico',
    bloodType: 'O-',
    imageUrl: 'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?w=200&h=200&fit=crop',
  ),
];
