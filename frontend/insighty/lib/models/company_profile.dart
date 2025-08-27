class CompanyProfile {
  final String companyName;
  final String? companyDescription;
  final String? industry;
  final String? websiteUrl;
  final String? companySize;
  final String? location;

  CompanyProfile({
    required this.companyName,
    this.companyDescription,
    this.industry,
    this.websiteUrl,
    this.companySize,
    this.location,
  });

  factory CompanyProfile.fromJson(Map<String, dynamic> json) {
    return CompanyProfile(
      companyName: json['company_name'],
      companyDescription: json['company_description'],
      industry: json['industry'],
      websiteUrl: json['website_url'],
      companySize: json['company_size'],
      location: json['location'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'company_name': companyName,
      'company_description': companyDescription,
      'industry': industry,
      'website_url': websiteUrl,
      'company_size': companySize,
      'location': location,
    };
  }
}
