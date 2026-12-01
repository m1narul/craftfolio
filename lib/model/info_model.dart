class InfoModel {
  final String name;
  final String headline;
  final String availability;
  final String location;
  final String profileImage;
  final Map<String, String> contact;
  final String summary;
  final List<StatItem> stats;
  final Map<String, List<String>> skills;
  final List<Experience> experience;
  final Education? education;
  final List<Project> projects;

  InfoModel({
    required this.name,
    required this.headline,
    required this.availability,
    required this.location,
    required this.profileImage,
    required this.contact,
    required this.summary,
    required this.stats,
    required this.skills,
    required this.experience,
    this.education,
    required this.projects,
  });

  factory InfoModel.fromJson(Map<String, dynamic> json) {
    final rawSkills = (json["skills"] as Map?) ?? {};
    final parsedSkills = <String, List<String>>{};
    rawSkills.forEach((k, v) {
      if (v is List) {
        parsedSkills[k.toString()] = v.map((e) => e.toString()).toList();
      }
    });

    final rawContact = (json["contact"] as Map?) ?? {};
    final parsedContact = <String, String>{};
    rawContact.forEach((k, v) {
      if (v != null && v.toString().trim().isNotEmpty) {
        parsedContact[k.toString()] = v.toString();
      }
    });

    return InfoModel(
      name: (json["name"] ?? "Minarul Ali").toString(),
      headline: (json["headline"] ?? "Mobile & AI Systems Architect").toString(),
      availability: (json["availability"] ?? "Available for Global Remote · US / UK / AU / Worldwide").toString(),
      location: (json["location"] ?? "Remote · India (IST)").toString(),
      profileImage: (json["profile_image"] ?? "").toString(),
      contact: parsedContact,
      summary: (json["summary"] ?? "").toString(),
      stats: ((json["stats"] as List?) ?? [])
          .whereType<Map>()
          .map((s) => StatItem.fromJson(Map<String, dynamic>.from(s)))
          .toList(),
      skills: parsedSkills,
      experience: ((json["experience"] as List?) ?? [])
          .whereType<Map>()
          .map((exp) => Experience.fromJson(Map<String, dynamic>.from(exp)))
          .toList(),
      education: json["education"] is Map
          ? Education.fromJson(Map<String, dynamic>.from(json["education"] as Map))
          : null,
      projects: ((json["projects"] as List?) ?? [])
          .whereType<Map>()
          .toList()
          .asMap()
          .entries
          .map((e) => Project.fromJson(Map<String, dynamic>.from(e.value), e.key))
          .toList(),
    );
  }
}

class StatItem {
  final String value;
  final String label;

  StatItem({required this.value, required this.label});

  factory StatItem.fromJson(Map<String, dynamic> json) {
    return StatItem(
      value: (json["value"] ?? "").toString(),
      label: (json["label"] ?? "").toString(),
    );
  }
}

class Experience {
  final String title;
  final String company;
  final String duration;
  final String location;
  final List<String> responsibilities;

  Experience({
    required this.title,
    required this.company,
    required this.duration,
    this.location = "",
    this.responsibilities = const [],
  });

  factory Experience.fromJson(Map<String, dynamic> json) {
    return Experience(
      title: (json["title"] ?? "").toString(),
      company: (json["company"] ?? "").toString(),
      duration: (json["duration"] ?? "").toString(),
      location: (json["location"] ?? "").toString(),
      responsibilities: ((json["responsibilities"] as List?) ?? [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}

class Education {
  final String degree;
  final String university;
  final String duration;

  Education({required this.degree, required this.university, required this.duration});

  factory Education.fromJson(Map<String, dynamic> json) {
    return Education(
      degree: (json["degree"] ?? "").toString(),
      university: (json["university"] ?? "").toString(),
      duration: (json["duration"] ?? "").toString(),
    );
  }
}

class Project {
  final String id;
  final String name;
  final String tagline;
  final String description;
  final List<String> highlights;
  final List<String> stack;
  final String link;
  final String image;
  final String video;
  final String audio;
  final bool featured;

  Project({
    required this.id,
    required this.name,
    this.tagline = "",
    required this.description,
    this.highlights = const [],
    this.stack = const [],
    this.link = "",
    this.image = "",
    this.video = "",
    this.audio = "",
    this.featured = true,
  });

  factory Project.fromJson(Map<String, dynamic> json, [int idx = 0]) {
    return Project(
      id: (json["id"] ?? "proj-$idx").toString(),
      name: (json["name"] ?? "").toString(),
      tagline: (json["tagline"] ?? "").toString(),
      description: (json["description"] ?? "").toString(),
      highlights: ((json["highlights"] as List?) ?? []).map((e) => e.toString()).toList(),
      stack: ((json["stack"] as List?) ?? []).map((e) => e.toString()).toList(),
      link: (json["link"] ?? "").toString(),
      image: (json["image"] ?? "").toString(),
      video: (json["video"] ?? "").toString(),
      audio: (json["audio"] ?? "").toString(),
      featured: json["featured"] != false,
    );
  }
}
