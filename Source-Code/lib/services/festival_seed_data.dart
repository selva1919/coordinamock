import '../models/festival_models.dart';

abstract final class FestivalSeedData {
  static List<FestivalPlan> plans() => const [
        FestivalPlan(
          id: 'pln-1',
          name: 'Maple Lights Festival',
          dateRange: 'Jan 16 – 17',
          venue: 'Maple Street Square',
          budgetEstimate: '\$2,400',
          expectedGuests: 350,
          description:
              'Annual lantern parade, local food fair, and acoustic family stage.',
          isActive: true,
        ),
        FestivalPlan(
          id: 'pln-2',
          name: 'Spring Blossom Market',
          dateRange: 'Mar 21 – 22',
          venue: 'East Lawn Pavilion',
          budgetEstimate: '\$1,650',
          expectedGuests: 220,
          description:
              'Neighbourhood plant swap, handmade crafts, and brunch stalls.',
        ),
        FestivalPlan(
          id: 'pln-3',
          name: 'Monsoon Music Evening',
          dateRange: 'Jun 12',
          venue: 'Bandstand Stage',
          budgetEstimate: '\$1,200',
          expectedGuests: 180,
          description:
              'Open-mic acoustic night with tea booths and covered seating.',
        ),
      ];

  static List<FestivalNeed> needs() => const [
        FestivalNeed(
          id: 'ned-1',
          name: 'Folding chairs',
          category: 'Seating',
          quantity: 60,
          unitCost: 3.5,
          status: NeedStatus.ordered,
          notes: 'Deliver to Bandstand by Saturday 1 PM.',
        ),
        FestivalNeed(
          id: 'ned-2',
          name: 'LED festoon string lights',
          category: 'Lighting',
          quantity: 12,
          unitCost: 18.0,
          status: NeedStatus.ready,
          notes: 'Tested with extension reels.',
        ),
        FestivalNeed(
          id: 'ned-3',
          name: 'Compostable plates (pack of 50)',
          category: 'Food Zone',
          quantity: 10,
          unitCost: 9.0,
          status: NeedStatus.needed,
          notes: 'Order eco-certified supplier.',
        ),
        FestivalNeed(
          id: 'ned-4',
          name: 'First-aid supply kit',
          category: 'Safety',
          quantity: 2,
          unitCost: 32.0,
          status: NeedStatus.ready,
          notes: 'Assigned to Main Gate tent.',
        ),
      ];

  static List<JournalEntry> journalEntries() => const [
        JournalEntry(
          id: 'jrn-1',
          title: 'Approved pedestrian-only hours',
          content:
              'Committee agreed to close Maple Street between 2nd and 4th Ave from 4:00 PM to 10:30 PM on Saturday for safety.',
          author: 'Meera Nair',
          dateLabel: 'Dec 29 • 7:30 PM',
          type: JournalEntryType.decision,
        ),
        JournalEntry(
          id: 'jrn-2',
          title: 'Decor team completed festoon test',
          content:
              'All 12 LED string lights passed dry-run inspection along the main square arch.',
          author: 'Vikram S.',
          dateLabel: 'Dec 30 • 11:15 AM',
          type: JournalEntryType.progress,
        ),
        JournalEntry(
          id: 'jrn-3',
          title: 'Allergy signage reminder for food stalls',
          content:
              'Ask each home-chef stall to display nut, dairy, and gluten tags beside their menu cards.',
          author: 'Arjun Rao',
          dateLabel: 'Dec 31 • 9:00 AM',
          type: JournalEntryType.note,
        ),
      ];

  static List<FestivalEvent> events() => const [
        FestivalEvent(
          id: 'evt-1',
          title: 'Opening Lantern Parade',
          dateLabel: 'Sat, Jan 16',
          timeSlot: '5:30 PM – 6:30 PM',
          venue: 'Maple Street Square',
          coordinator: 'Meera Nair',
          category: 'Cultural',
          notes: 'Gather near the north fountain with paper lanterns.',
          rsvpCount: 64,
        ),
        FestivalEvent(
          id: 'evt-2',
          title: 'Community Food Fair',
          dateLabel: 'Sat, Jan 16',
          timeSlot: '6:30 PM – 9:00 PM',
          venue: 'East Lawn Pavilion',
          coordinator: 'Arjun Rao',
          category: 'Food',
          notes: '12 home-chef stalls with vegetarian & allergy labels.',
          rsvpCount: 112,
        ),
        FestivalEvent(
          id: 'evt-3',
          title: 'Acoustic Folk & Kids Stage',
          dateLabel: 'Sun, Jan 17',
          timeSlot: '4:00 PM – 6:00 PM',
          venue: 'Bandstand Stage',
          coordinator: 'Priya Menon',
          category: 'Music',
          notes: 'Soundcheck starts at 3:15 PM; bring extra chairs.',
          rsvpCount: 78,
        ),
        FestivalEvent(
          id: 'evt-4',
          title: 'Craft & Rangoli Workshop',
          dateLabel: 'Sun, Jan 17',
          timeSlot: '10:00 AM – 12:00 PM',
          venue: 'Community Hall',
          coordinator: 'David Thomas',
          category: 'Workshop',
          notes: 'Supplies provided for up to 40 neighbourhood families.',
          rsvpCount: 39,
        ),
      ];

  static List<FestivalTask> tasks() => const [
        FestivalTask(
          id: 'tsk-1',
          title: 'Confirm generator backup for bandstand',
          category: 'Power',
          assignee: 'Vikram S.',
          dueLabel: 'Fri 6 PM',
          priority: TaskPriority.high,
        ),
        FestivalTask(
          id: 'tsk-2',
          title: 'Hang festoon lights across Maple Street',
          category: 'Decor',
          assignee: 'Decor Team',
          dueLabel: 'Sat 11 AM',
          priority: TaskPriority.high,
          isCompleted: true,
        ),
        FestivalTask(
          id: 'tsk-3',
          title: 'Set up waste sorting & compost bins',
          category: 'Cleanup',
          assignee: 'Green Squad',
          dueLabel: 'Sat 3 PM',
          priority: TaskPriority.medium,
        ),
        FestivalTask(
          id: 'tsk-4',
          title: 'Print stall map & emergency contact cards',
          category: 'Signage',
          assignee: 'Ananya K.',
          dueLabel: 'Fri 2 PM',
          priority: TaskPriority.low,
          isCompleted: true,
        ),
        FestivalTask(
          id: 'tsk-5',
          title: 'Stock first-aid tent near main gate',
          category: 'Safety',
          assignee: 'Dr. Kavita',
          dueLabel: 'Sat 4 PM',
          priority: TaskPriority.high,
        ),
      ];

  static List<VolunteerMember> volunteers() => const [
        VolunteerMember(
          id: 'vol-1',
          name: 'Meera Nair',
          role: 'Stage Lead',
          shift: 'Sat 4–9 PM',
          zone: 'Bandstand',
          phone: '555-0142',
          isCheckedIn: true,
        ),
        VolunteerMember(
          id: 'vol-2',
          name: 'Arjun Rao',
          role: 'Food Zone Coordinator',
          shift: 'Sat 5–10 PM',
          zone: 'East Lawn',
          phone: '555-0188',
          isCheckedIn: true,
        ),
        VolunteerMember(
          id: 'vol-3',
          name: 'Priya Menon',
          role: 'Guest Welcome',
          shift: 'Sun 3–7 PM',
          zone: 'Main Gate',
          phone: '555-0164',
        ),
        VolunteerMember(
          id: 'vol-4',
          name: 'David Thomas',
          role: 'Logistics & Tables',
          shift: 'Sat 2–6 PM',
          zone: 'Community Hall',
          phone: '555-0197',
        ),
      ];

  static List<FestivalAnnouncement> announcements() => const [
        FestivalAnnouncement(
          id: 'ann-1',
          title: 'Road closure notice',
          message:
              'Maple Street between 2nd and 4th Ave will be pedestrian-only on Sat from 4:00 PM to 10:30 PM.',
          author: 'Festival Committee',
          timestampLabel: '2h ago',
          isPinned: true,
        ),
        FestivalAnnouncement(
          id: 'ann-2',
          title: 'Volunteer briefing at 4 PM',
          message:
              'All Saturday shift leads please meet at the Community Hall porch for badges and walkie-talkies.',
          author: 'Meera Nair',
          timestampLabel: '5h ago',
        ),
        FestivalAnnouncement(
          id: 'ann-3',
          title: 'Bring reusable bottles',
          message:
              'Free filtered water refill stations are available beside the Bandstand and East Lawn.',
          author: 'Green Squad',
          timestampLabel: '1d ago',
        ),
      ];
}
