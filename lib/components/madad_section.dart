import 'package:jaspr/jaspr.dart';
import 'package:rexios_dev/components/project_widgets.dart';

class MadadSection extends StatelessComponent {
  const MadadSection({super.key});

  @override
  Component build(BuildContext context) {
    return const FeaturedProject(
      title: 'Project Madad Maps',
      stack: 'Flutter/Firebase · Archived',
      description:
          'A live-updating map of hospital bed, oxygen, and ventilator availability across India built during the COVID-19 pandemic. A Firebase Cloud Function periodically scraped hundreds of government websites and stored availability data in a Realtime Database for the web app to display.',
      imageSrc: 'images/pmm.webp',
      imageAlt: 'Project Madad Maps',
      imageWidth: 1717,
      imageHeight: 1010,
    );
  }
}
