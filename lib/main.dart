import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const OurStoryApp());
}

class OurStoryApp extends StatelessWidget {
  const OurStoryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'حكايتنا',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Arial',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE85D75),
        ),
      ),
      home: const HomePage(),
    );
  }
}

// ============================================================
// MEMORY MODEL
// ============================================================

class Memory {
  final String id;
  final String title;
  final String date;
  final String place;
  final String description;
  final String emoji;
  final List<String> images;

  Memory({
    required this.id,
    required this.title,
    required this.date,
    required this.place,
    required this.description,
    required this.emoji,
    this.images = const [],
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'date': date,
      'place': place,
      'description': description,
      'emoji': emoji,
      'images': images,
    };
  }

  factory Memory.fromJson(Map<String, dynamic> json) {
    return Memory(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      date: json['date'] ?? '',
      place: json['place'] ?? '',
      description: json['description'] ?? '',
      emoji: json['emoji'] ?? '❤️',
      images: List<String>.from(json['images'] ?? []),
    );
  }
}

// ============================================================
// HOME
// ============================================================

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int currentIndex = 0;

  List<Memory> memories = [];

  String? childhoodImage;

  final ImagePicker picker = ImagePicker();

  final List<Memory> defaultMemories = [
    Memory(
      id: 'fatihah',
      title: 'قراءة الفاتحة 🤍',
      date: '22/4',
      place: 'بداية حكايتنا',
      description:
          'اليوم اللي صارت فيه حكايتنا خطوة رسمية، وصار إلنا طريق واحد نمشيه سوا 🤍',
      emoji: '🤍',
    ),
    Memory(
      id: 'airport',
      title: 'اللقاء الأول ✈️',
      date: '17/7',
      place: 'مطار حلب',
      description:
          'بعد انتظار ومسافات، كانت أحلى لحظة وصول لأنك كنتِ هناك ❤️',
      emoji: '✈️',
    ),
    Memory(
      id: 'zaffaran',
      title: 'قهوة زعفران ☕',
      date: '',
      place: 'قهوة زعفران',
      description:
          'بين فنجان قهوة وضحكة حلوة، صارت هالقعدة واحدة من الذكريات اللي ما بتننسى ☕❤️',
      emoji: '☕',
    ),
    Memory(
      id: 'engagement',
      title: 'يوم الخطبة 💍',
      date: '25/7',
      place: 'مطعم بيرويا - قلعة حلب',
      description:
          'بين مكان يحمل تاريخ مدينة كاملة، بدأنا نكتب تاريخنا نحنا الاثنين 💍❤️',
      emoji: '💍',
    ),
  ];

  @override
  void initState() {
    super.initState();
    loadEverything();
  }

  Future<void> loadEverything() async {
    final prefs = await SharedPreferences.getInstance();

    final savedMemories = prefs.getString('memories');
    final savedChildhoodImage =
        prefs.getString('childhood_image');

    if (savedMemories == null) {
      memories = List.from(defaultMemories);
    } else {
      final decoded = jsonDecode(savedMemories) as List;

      memories = decoded
          .map(
            (item) => Memory.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList();
    }

    setState(() {
      childhoodImage = savedChildhoodImage;
    });
  }

  Future<void> saveMemories() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      'memories',
      jsonEncode(
        memories.map((memory) => memory.toJson()).toList(),
      ),
    );
  }

  Future<void> chooseChildhoodImage() async {
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 90,
    );

    if (image == null) return;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      'childhood_image',
      image.path,
    );

    setState(() {
      childhoodImage = image.path;
    });
  }

  void addMemory(Memory memory) {
    setState(() {
      memories.add(memory);
    });

    saveMemories();
  }

  void deleteMemory(String id) {
    setState(() {
      memories.removeWhere(
        (memory) => memory.id == id,
      );
    });

    saveMemories();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F9),

      body: SafeArea(
        child: currentIndex == 0
            ? StoryPage(
                memories: memories,
                childhoodImage: childhoodImage,
                onChangeChildhoodImage:
                    chooseChildhoodImage,
              )
            : MemoriesPage(
                memories: memories,
                onDelete: deleteMemory,
              ),
      ),

      floatingActionButton: currentIndex == 1
          ? FloatingActionButton.extended(
              backgroundColor:
                  const Color(0xFFE85D75),
              foregroundColor: Colors.white,
              onPressed: () async {
                final memory =
                    await Navigator.push<Memory>(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        const AddMemoryPage(),
                  ),
                );

                if (memory != null) {
                  addMemory(memory);
                }
              },
              icon: const Icon(Icons.add),
              label: const Text(
                'إضافة ذكرى',
              ),
            )
          : null,

      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        selectedIndex: currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(
              Icons.favorite_border,
            ),
            selectedIcon: Icon(
              Icons.favorite,
            ),
            label: 'حكايتنا',
          ),
          NavigationDestination(
            icon: Icon(
              Icons.photo_library_outlined,
            ),
            selectedIcon: Icon(
              Icons.photo_library,
            ),
            label: 'ذكرياتنا',
          ),
        ],
      ),
    );
  }
}

// ============================================================
// STORY PAGE
// ============================================================

class StoryPage extends StatelessWidget {
  final List<Memory> memories;
  final String? childhoodImage;
  final VoidCallback onChangeChildhoodImage;

  const StoryPage({
    super.key,
    required this.memories,
    required this.childhoodImage,
    required this.onChangeChildhoodImage,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 20),

          const Text(
            'حكايتنا ❤️',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 38,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 10),

          const Text(
            'من أيام الطفولة... إلى اليوم\nوكل صورة إلها حكاية 🤍',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 17,
              height: 1.8,
              color: Colors.black54,
            ),
          ),

          const SizedBox(height: 28),

          // ==================================================
          // CHILDHOOD PHOTO
          // ==================================================

          GestureDetector(
            onTap: onChangeChildhoodImage,
            child: Container(
              height: 330,
              width: double.infinity,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                    BorderRadius.circular(30),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x18000000),
                    blurRadius: 25,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              child: childhoodImage != null &&
                      File(childhoodImage!).existsSync()
                  ? Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.file(
                          File(childhoodImage!),
                          fit: BoxFit.cover,
                        ),

                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          child: Container(
                            padding:
                                const EdgeInsets.all(18),
                            color: Colors.black45,
                            child: const Text(
                              'من زمان... وكانت صورتنا تجمعنا ❤️',
                              textAlign:
                                  TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  : const Column(
                      mainAxisAlignment:
                          MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_a_photo_outlined,
                          size: 65,
                          color: Color(0xFFE85D75),
                        ),
                        SizedBox(height: 15),
                        Text(
                          'أضف صورتنا ونحن صغار ❤️',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'اضغط هنا لاختيار الصورة',
                          style: TextStyle(
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
            ),
          ),

          const SizedBox(height: 45),

          const Text(
            'رحلتنا ⏳',
            style: TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 20),

          ...memories.map(
            (memory) => TimelineCard(
              memory: memory,
            ),
          ),

          const SizedBox(height: 30),

          Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius:
                  BorderRadius.circular(28),
            ),
            child: const Column(
              children: [
                Text(
                  '♾️',
                  style: TextStyle(
                    fontSize: 60,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'القصة لسا بأولها',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'وكل يوم جديد رح يكون ذكرى جديدة ❤️',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    height: 1.8,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

// ============================================================
// TIMELINE CARD
// ============================================================

class TimelineCard extends StatelessWidget {
  final Memory memory;

  const TimelineCard({
    super.key,
    required this.memory,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => MemoryDetailsPage(
              memory: memory,
            ),
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.only(
          bottom: 15,
        ),
        elevation: 0,
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                memory.emoji,
                style: const TextStyle(
                  fontSize: 40,
                ),
              ),

              const SizedBox(width: 15),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    if (memory.date.isNotEmpty)
                      Container(
                        padding:
                            const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 4,
                        ),
                        decoration:
                            BoxDecoration(
                          color: const Color(
                            0xFFFFE4E9,
                          ),
                          borderRadius:
                              BorderRadius.circular(
                            20,
                          ),
                        ),
                        child: Text(
                          memory.date,
                        ),
                      ),

                    const SizedBox(height: 8),

                    Text(
                      memory.title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      '📍 ${memory.place}',
                      style: const TextStyle(
                        color: Colors.black54,
                      ),
                    ),

                    const SizedBox(height: 7),

                    Text(
                      memory.description,
                      maxLines: 3,
                      overflow:
                          TextOverflow.ellipsis,
                      style: const TextStyle(
                        height: 1.6,
                      ),
                    ),

                    if (memory.images.isNotEmpty)
                      Padding(
                        padding:
                            const EdgeInsets.only(
                          top: 10,
                        ),
                        child: Text(
                          '📸 ${memory.images.length} صورة',
                          style: const TextStyle(
                            color:
                                Color(0xFFE85D75),
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              const Icon(
                Icons.chevron_left,
                color: Colors.black26,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// MEMORIES PAGE
// ============================================================

class MemoriesPage extends StatelessWidget {
  final List<Memory> memories;
  final Function(String) onDelete;

  const MemoriesPage({
    super.key,
    required this.memories,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 20),

          const Text(
            '📦 خزنة ذكرياتنا',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 31,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          const Text(
            'كل صورة، كل لحظة، وكل مكان...\nمحفوظين هون ❤️',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.black54,
              height: 1.7,
            ),
          ),

          const SizedBox(height: 30),

          ...memories.map(
            (memory) => GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        MemoryDetailsPage(
                      memory: memory,
                    ),
                  ),
                );
              },
              child: Card(
                margin: const EdgeInsets.only(
                  bottom: 12,
                ),
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.all(10),
                  leading: memory.images.isNotEmpty &&
                          File(
                            memory.images.first,
                          ).existsSync()
                      ? ClipRRect(
                          borderRadius:
                              BorderRadius.circular(
                            12,
                          ),
                          child: Image.file(
                            File(
                              memory.images.first,
                            ),
                            width: 65,
                            height: 65,
                            fit: BoxFit.cover,
                          ),
                        )
                      : Text(
                          memory.emoji,
                          style: const TextStyle(
                            fontSize: 30,
                          ),
                        ),
                  title: Text(
                    memory.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    '${memory.date} • ${memory.place}',
                  ),
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.red,
                    ),
                    onPressed: () {
                      onDelete(memory.id);
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// ADD MEMORY
// ============================================================

class AddMemoryPage extends StatefulWidget {
  const AddMemoryPage({super.key});

  @override
  State<AddMemoryPage> createState() =>
      _AddMemoryPageState();
}

class _AddMemoryPageState
    extends State<AddMemoryPage> {
  final titleController =
      TextEditingController();

  final dateController =
      TextEditingController();

  final placeController =
      TextEditingController();

  final descriptionController =
      TextEditingController();

  final ImagePicker picker = ImagePicker();

  String selectedEmoji = '❤️';

  List<String> selectedImages = [];

  final emojis = [
    '❤️',
    '🤍',
    '📸',
    '🎥',
    '✈️',
    '☕',
    '💍',
    '🌹',
    '🎉',
    '🏠',
    '🌙',
  ];

  Future<void> chooseImages() async {
    final List<XFile> images =
        await picker.pickMultiImage(
      imageQuality: 85,
    );

    if (images.isEmpty) return;

    setState(() {
      selectedImages =
          images.map((image) => image.path).toList();
    });
  }

  void save() {
    if (titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'اكتب اسم الذكرى أولاً ❤️',
          ),
        ),
      );
      return;
    }

    final memory = Memory(
      id: DateTime.now()
          .millisecondsSinceEpoch
          .toString(),
      title: titleController.text.trim(),
      date: dateController.text.trim(),
      place: placeController.text.trim(),
      description:
          descriptionController.text.trim(),
      emoji: selectedEmoji,
      images: selectedImages,
    );

    Navigator.pop(context, memory);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'ذكرى جديدة ❤️',
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            GestureDetector(
              onTap: chooseImages,
              child: Container(
                height: 200,
                width: double.infinity,
                clipBehavior:
                    Clip.antiAlias,
                decoration: BoxDecoration(
                  color:
                      const Color(0xFFFFEEF1),
                  borderRadius:
                      BorderRadius.circular(
                    22,
                  ),
                ),
                child: selectedImages.isNotEmpty
                    ? Image.file(
                        File(
                          selectedImages.first,
                        ),
                        fit: BoxFit.cover,
                      )
                    : const Column(
                        mainAxisAlignment:
                            MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons
                                .add_photo_alternate_outlined,
                            size: 55,
                            color:
                                Color(0xFFE85D75),
                          ),
                          SizedBox(height: 10),
                          Text(
                            'أضف صور الذكرى 📸',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            'يمكنك اختيار أكثر من صورة',
                            style: TextStyle(
                              color:
                                  Colors.black54,
                            ),
                          ),
                        ],
                      ),
              ),
            ),

            if (selectedImages.isNotEmpty)
              Padding(
                padding:
                    const EdgeInsets.only(top: 10),
                child: Text(
                  'تم اختيار ${selectedImages.length} صورة ❤️',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color:
                        Color(0xFFE85D75),
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
              ),

            const SizedBox(height: 20),

            TextField(
              controller: titleController,
              decoration:
                  const InputDecoration(
                labelText: 'عنوان الذكرى',
                border:
                    OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: dateController,
              decoration:
                  const InputDecoration(
                labelText: 'التاريخ',
                hintText:
                    'مثلاً 25/7/2026',
                border:
                    OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: placeController,
              decoration:
                  const InputDecoration(
                labelText: 'المكان 📍',
                border:
                    OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: emojis.map(
                (emoji) {
                  return ChoiceChip(
                    label: Text(
                      emoji,
                      style:
                          const TextStyle(
                        fontSize: 23,
                      ),
                    ),
                    selected:
                        emoji == selectedEmoji,
                    onSelected: (_) {
                      setState(() {
                        selectedEmoji =
                            emoji;
                      });
                    },
                  );
                },
              ).toList(),
            ),

            const SizedBox(height: 20),

            TextField(
              controller:
                  descriptionController,
              maxLines: 6,
              decoration:
                  const InputDecoration(
                labelText:
                    'احكي عن الذكرى ❤️',
                hintText:
                    'شو صار بهاليوم؟ شو كان شعورك؟',
                border:
                    OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 25),

            FilledButton.icon(
              onPressed: save,
              icon: const Icon(
                Icons.favorite,
              ),
              label: const Padding(
                padding:
                    EdgeInsets.all(15),
                child: Text(
                  'حفظ الذكرى ❤️',
                  style: TextStyle(
                    fontSize: 17,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// MEMORY DETAILS
// ============================================================

class MemoryDetailsPage
    extends StatelessWidget {
  final Memory memory;

  const MemoryDetailsPage({
    super.key,
    required this.memory,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor:
            const Color(0xFFFFF8F9),

        appBar: AppBar(
          title: Text(memory.title),
        ),

        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (memory.images.isNotEmpty)
              SizedBox(
                height: 300,
                child: PageView.builder(
                  itemCount:
                      memory.images.length,
                  itemBuilder:
                      (context, index) {
                    final path =
                        memory.images[index];

                    if (!File(path)
                        .existsSync()) {
                      return Container(
                        color: Colors.grey[200],
                        child: const Icon(
                          Icons.broken_image,
                          size: 50,
                        ),
                      );
                    }

                    return Padding(
                      padding:
                          const EdgeInsets.only(
                        bottom: 10,
                      ),
                      child: ClipRRect(
                        borderRadius:
                            BorderRadius.circular(
                          25,
                        ),
                        child: Image.file(
                          File(path),
                          fit: BoxFit.cover,
                        ),
                      ),
                    );
                  },
                ),
              )
            else
              Container(
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      BorderRadius.circular(
                    25,
                  ),
                ),
                child: Center(
                  child: Text(
                    memory.emoji,
                    style: const TextStyle(
                      fontSize: 70,
                    ),
                  ),
                ),
              ),

            const SizedBox(height: 25),

            Text(
              memory.title,
              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            if (memory.date.isNotEmpty)
              Text(
                '📅 ${memory.date}',
                style: const TextStyle(
                  fontSize: 16,
                ),
              ),

            const SizedBox(height: 7),

            Text(
              '📍 ${memory.place}',
              style: const TextStyle(
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 25),

            Container(
              padding:
                  const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                    BorderRadius.circular(
                  22,
                ),
              ),
              child: Text(
                memory.description.isEmpty
                    ? 'ما كتبنا شي عن هالذكرى لسا ❤️'
                    : memory.description,
                style: const TextStyle(
                  fontSize: 17,
                  height: 2,
                ),
              ),
            ),

            const SizedBox(height: 30),

            if (memory.images.length > 1)
              Text(
                '📸 صور الذكرى',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

            if (memory.images.length > 1)
              const SizedBox(height: 15),

            if (memory.images.length > 1)
              GridView.builder(
                shrinkWrap: true,
                physics:
                    const NeverScrollableScrollPhysics(),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemCount:
                    memory.images.length,
                itemBuilder:
                    (context, index) {
                  final path =
                      memory.images[index];

                  return ClipRRect(
                    borderRadius:
                        BorderRadius.circular(
                      15,
                    ),
                    child: Image.file(
                      File(path),
                      fit: BoxFit.cover,
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}