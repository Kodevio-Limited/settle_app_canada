/// Tier ordering per R5: Official -> Free help -> Sponsored.
enum ResourceTier { official, freeHelp, sponsored }

extension ResourceTierLabel on ResourceTier {
  String get label => switch (this) {
        ResourceTier.official => 'Official',
        ResourceTier.freeHelp => 'Free help',
        ResourceTier.sponsored => 'Sponsored',
      };
}

class LegalHelpResource {
  final String name;
  final String description;
  final ResourceTier tier;
  final String contactLabel;
  final String? actionLabel;
  final String? routePath;
  final String? externalUrl;
  final PartnerDetailData? partnerExtra;

  const LegalHelpResource({
    required this.name,
    required this.description,
    required this.tier,
    required this.contactLabel,
    this.actionLabel,
    this.routePath,
    this.externalUrl,
    this.partnerExtra,
  });
}

class PartnerDetailData {
  final String name;
  final String category;
  final String summary;
  final List<String> whatTheyOffer;
  final String disclosure;
  final String? websiteUrl;

  const PartnerDetailData({
    required this.name,
    required this.category,
    required this.summary,
    required this.whatTheyOffer,
    required this.disclosure,
    this.websiteUrl,
  });
}

const PartnerDetailData defaultSponsoredPartner = PartnerDetailData(
  name: 'Newcomer Welcome Partner',
  category: 'Sponsored · Newcomer services',
  summary:
      'Licensed or vetted service provider offering newcomer-specific plans and support.',
  whatTheyOffer: [
    'Dedicated newcomer onboarding with no Canadian credit history required',
    'Transparent pricing with no hidden cancellation fees',
    'Multilingual customer support',
  ],
  disclosure:
      'Settle may receive a referral fee if you sign up. Official and free community options are always listed first.',
  websiteUrl: 'https://www.canada.ca/en/financial-consumer-agency.html',
);

const PartnerDetailData lawFirmPartner = PartnerDetailData(
  name: '[Immigration law firm] · Mississauga',
  category: 'Sponsored · Licensed lawyer',
  summary:
      'Licensed lawyer · Arabic, French, English · flat-fee consultations. Paid placement shown after official and free options.',
  whatTheyOffer: [
    'PR, sponsorship & citizenship consultations',
    'Arabic, French, English spoken',
    'Verified Law Society of Ontario registration',
  ],
  disclosure:
      'Settle never takes referral fees from lawyers or immigration consultants. Always verify Law Society standing.',
  websiteUrl: 'https://lso.ca/public-resources/finding-a-lawyer-or-paralegal',
);

const PartnerDetailData ciccPartner = PartnerDetailData(
  name: '[Licensed consultant] · R000000',
  category: 'Sponsored · CICC licensee',
  summary:
      'CICC licensee · register: college-ic.ca. Paid placement shown after official and free options.',
  whatTheyOffer: [
    'Regulated Canadian Immigration Consultant (RCIC)',
    'Work permit, study permit & PR guidance',
    'Verify licence number at college-ic.ca before paying',
  ],
  disclosure:
      'Settle never takes referral fees from consultants. Always check the CICC public register first.',
  websiteUrl: 'https://college-ic.ca/protecting-the-public/find-an-immigration-consultant',
);

/// Official & Free help options first (per LegalHelp.dc.html 13.3 & R5).
const List<LegalHelpResource> freeLegalHelpResources = [
  LegalHelpResource(
    name: 'IRCC Client Support Centre',
    description: 'Official federal immigration information, status checks, and application guides.',
    tier: ResourceTier.official,
    contactLabel: '1-888-242-2100 · canada.ca/immigration',
    externalUrl: 'https://www.canada.ca/en/immigration-refugees-citizenship/corporate/contact-ircc/client-support-centre.html',
  ),
  LegalHelpResource(
    name: 'Law Society Referral Service',
    description: 'Free 30-minute consultation · ask for your language',
    tier: ResourceTier.freeHelp,
    contactLabel: 'lsrs.lso.ca',
    externalUrl: 'https://lsrs.lso.ca',
  ),
  LegalHelpResource(
    name: 'Community Legal Clinics & Legal Aid Ontario',
    description: 'Free for low-income households (905-896-2050) · refugee & immigration matters',
    tier: ResourceTier.freeHelp,
    contactLabel: 'legalaid.on.ca · 905-896-2050',
    externalUrl: 'https://www.legalaid.on.ca',
  ),
];

/// Directory verification links ("Check anyone before you pay").
const List<LegalHelpResource> directoryResources = [
  LegalHelpResource(
    name: 'Consultant register (CICC)',
    description: 'Verify any Regulated Canadian Immigration Consultant before paying',
    tier: ResourceTier.official,
    contactLabel: 'college-ic.ca ↗',
    externalUrl: 'https://college-ic.ca/protecting-the-public/find-an-immigration-consultant',
  ),
  LegalHelpResource(
    name: 'Lawyer and paralegal directory (Law Society)',
    description: 'Check Law Society of Ontario standing and discipline history',
    tier: ResourceTier.official,
    contactLabel: 'lso.ca ↗',
    externalUrl: 'https://lso.ca/public-resources/finding-a-lawyer-or-paralegal',
  ),
];

/// Sponsored licensed professionals (shown last, never paid per referral).
const List<LegalHelpResource> licensedProfessionalResources = [
  LegalHelpResource(
    name: '[Immigration law firm] · Mississauga',
    description: 'Licensed lawyer · Arabic, French, English · flat-fee consultations',
    tier: ResourceTier.sponsored,
    contactLabel: 'See profile',
    actionLabel: 'See profile',
    routePath: '/partner-detail',
    partnerExtra: lawFirmPartner,
  ),
  LegalHelpResource(
    name: '[Licensed consultant] · R000000',
    description: 'CICC licensee · register: college-ic.ca',
    tier: ResourceTier.sponsored,
    contactLabel: 'View profile',
    actionLabel: 'View profile',
    routePath: '/partner-detail',
    partnerExtra: ciccPartner,
  ),
];

/// Combined list for backwards compatibility in tests.
const List<LegalHelpResource> legalHelpResources = [
  ...freeLegalHelpResources,
  ...directoryResources,
  ...licensedProfessionalResources,
];
