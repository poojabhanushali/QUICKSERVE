import serviceAcImg from '../assets/images/service_ac_repair_1796962100827.jpg';
import serviceApplianceImg from '../assets/images/service_appliance_1796962100590.jpg';
import serviceElectricalImg from '../assets/images/service_electrical_1796962100335.jpg';
import serviceCleaningImg from '../assets/images/service_home_cleaning_1796962099714.jpg';
import servicePaintingImg from '../assets/images/service_painting_1796962100115.jpg';
import servicePlumbingImg from '../assets/images/service_plumbing_1796962098701.jpg';

export type BookingStatus = 'Upcoming' | 'Completed' | 'Cancelled';
export type SortOption = 'featured' | 'price_asc' | 'price_desc' | 'alpha';

export interface ServiceRecord {
  id: number;
  name: string;
  category: string;
  description: string;
  price: number;
  durationMinutes: number;
  imageUrl: string;
  isFeatured: boolean;
  isPopular: boolean;
  isActive: boolean;
}

export interface TimeSlotRecord {
  id: number;
  startTime: string;
  endTime: string;
  sortOrder: number;
  isActive: boolean;
}

export interface BookingRecord {
  id: number;
  bookingReference: string;
  serviceId: number;
  serviceNameSnapshot: string;
  bookingDate: string; // YYYY-MM-DD
  timeSlotId: number;
  startTimeSnapshot: string;
  endTimeSnapshot: string;
  priceSnapshot: number;
  durationSnapshot: number;
  status: BookingStatus;
  notes?: string;
  isDemo: boolean;
  createdAt: string;
  updatedAt: string;
  cancelledAt: string | null;
}

export interface QuickServePreferences {
  darkMode: boolean;
  bookingReminders: boolean;
}

interface QuickServeStore {
  seeded: boolean;
  nextBookingId: number;
  services: ServiceRecord[];
  timeSlots: TimeSlotRecord[];
  bookings: BookingRecord[];
}

const DB_STORAGE_KEY = 'quickserve_mob015_sqlite_sim_v1';
const PREFS_STORAGE_KEY = 'quickserve_mob015_prefs_v1';

export function toStorageDate(date: Date): string {
  const y = date.getFullYear();
  const m = String(date.getMonth() + 1).padStart(2, '0');
  const d = String(date.getDate()).padStart(2, '0');
  return `${y}-${m}-${d}`;
}

export function addDays(base: Date, days: number): Date {
  const copy = new Date(base.getFullYear(), base.getMonth(), base.getDate());
  copy.setDate(copy.getDate() + days);
  return copy;
}

export function isValidBookingDate(dateStr: string): boolean {
  if (!/^\d{4}-\d{2}-\d{2}$/.test(dateStr)) return false;
  const todayStr = toStorageDate(new Date());
  return dateStr >= todayStr;
}

export function formatReadableDate(dateStr: string): string {
  const [y, m, d] = dateStr.split('-').map(Number);
  if (!y || !m || !d) return dateStr;
  const dt = new Date(y, m - 1, d);
  return dt.toLocaleDateString('en-IN', {
    weekday: 'short',
    day: 'numeric',
    month: 'short',
    year: 'numeric',
  });
}

export function formatInr(amount: number): string {
  return `₹${amount.toLocaleString('en-IN')}`;
}

export function formatDuration(minutes: number): string {
  if (minutes < 60) return `${minutes} mins`;
  const hrs = Math.floor(minutes / 60);
  const rem = minutes % 60;
  if (rem === 0) return hrs === 1 ? '1 hr' : `${hrs} hrs`;
  return `${hrs}h ${rem}m`;
}

export function generateBookingReference(): string {
  const now = new Date();
  const y = now.getFullYear();
  const m = String(now.getMonth() + 1).padStart(2, '0');
  const d = String(now.getDate()).padStart(2, '0');
  const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  let suffix = '';
  for (let i = 0; i < 5; i += 1) {
    suffix += alphabet[Math.floor(Math.random() * alphabet.length)];
  }
  return `QS-${y}${m}${d}-${suffix}`;
}

const SEEDED_SERVICES: ServiceRecord[] = [
  {
    id: 1,
    name: 'Home Cleaning',
    category: 'Cleaning',
    description:
      'Comprehensive living room, bedroom, kitchen surface sanitization, floor mopping, and dust removal using eco-safe agents.',
    price: 499,
    durationMinutes: 120,
    imageUrl: serviceCleaningImg,
    isFeatured: true,
    isPopular: true,
    isActive: true,
  },
  {
    id: 2,
    name: 'AC Repair',
    category: 'Appliances & HVAC',
    description:
      'Complete split and window AC diagnostic, coil & filter jet cleaning, airflow calibration, and cooling pressure check.',
    price: 799,
    durationMinutes: 90,
    imageUrl: serviceAcImg,
    isFeatured: true,
    isPopular: true,
    isActive: true,
  },
  {
    id: 3,
    name: 'Plumbing',
    category: 'Plumbing',
    description:
      'Leak resolution, faucet and mixer replacement, trap clearing, and water line pressure inspection by certified technicians.',
    price: 399,
    durationMinutes: 60,
    imageUrl: servicePlumbingImg,
    isFeatured: false,
    isPopular: true,
    isActive: true,
  },
  {
    id: 4,
    name: 'Electrical Repair',
    category: 'Electrical',
    description:
      'Switchboard troubleshooting, MCB circuit inspection, ceiling fan fitting, and recessed LED fixture installation.',
    price: 599,
    durationMinutes: 75,
    imageUrl: serviceElectricalImg,
    isFeatured: true,
    isPopular: false,
    isActive: true,
  },
  {
    id: 5,
    name: 'Painting',
    category: 'Painting',
    description:
      'Precision interior accent wall painting, surface putty touch-up, primer coat, and clean low-VOC matte finish.',
    price: 1499,
    durationMinutes: 240,
    imageUrl: servicePaintingImg,
    isFeatured: true,
    isPopular: false,
    isActive: true,
  },
  {
    id: 6,
    name: 'Appliance Repair',
    category: 'Appliances & HVAC',
    description:
      'Diagnostic servicing for front-load washing machines, frost-free refrigerators, and microwave ovens with genuine spares.',
    price: 699,
    durationMinutes: 90,
    imageUrl: serviceApplianceImg,
    isFeatured: false,
    isPopular: true,
    isActive: true,
  },
  {
    id: 7,
    name: 'Bathroom Cleaning',
    category: 'Cleaning',
    description:
      'Hard-water descaling for tiles, glass partitions, chrome fixtures, exhaust vent cleaning, and deep floor disinfection.',
    price: 349,
    durationMinutes: 60,
    imageUrl: '',
    isFeatured: false,
    isPopular: true,
    isActive: true,
  },
];

const SEEDED_TIME_SLOTS: TimeSlotRecord[] = [
  { id: 1, startTime: '09:00 AM', endTime: '10:00 AM', sortOrder: 1, isActive: true },
  { id: 2, startTime: '10:00 AM', endTime: '11:00 AM', sortOrder: 2, isActive: true },
  { id: 3, startTime: '11:00 AM', endTime: '12:00 PM', sortOrder: 3, isActive: true },
  { id: 4, startTime: '12:00 PM', endTime: '01:00 PM', sortOrder: 4, isActive: true },
  { id: 5, startTime: '02:00 PM', endTime: '03:00 PM', sortOrder: 5, isActive: true },
  { id: 6, startTime: '03:00 PM', endTime: '04:00 PM', sortOrder: 6, isActive: true },
  { id: 7, startTime: '04:00 PM', endTime: '05:00 PM', sortOrder: 7, isActive: true },
];

function buildDemoBookings(): BookingRecord[] {
  const today = new Date();
  const nowIso = today.toISOString();

  const makeRow = (
    id: number,
    ref: string,
    serviceIndex: number,
    dayOffset: number,
    slotIndex: number,
    status: BookingStatus,
    notes: string,
    cancelledAt: string | null = null,
  ): BookingRecord => {
    const svc = SEEDED_SERVICES[serviceIndex];
    const slot = SEEDED_TIME_SLOTS[slotIndex];
    return {
      id,
      bookingReference: ref,
      serviceId: svc.id,
      serviceNameSnapshot: svc.name,
      bookingDate: toStorageDate(addDays(today, dayOffset)),
      timeSlotId: slot.id,
      startTimeSnapshot: slot.startTime,
      endTimeSnapshot: slot.endTime,
      priceSnapshot: svc.price,
      durationSnapshot: svc.durationMinutes,
      status,
      notes,
      isDemo: true,
      createdAt: nowIso,
      updatedAt: nowIso,
      cancelledAt,
    };
  };

  return [
    makeRow(1, 'QS-DEMO-1001', 0, -12, 0, 'Completed', 'Demo completed living room & kitchen deep clean.'),
    makeRow(2, 'QS-DEMO-1002', 1, -5, 2, 'Completed', 'Demo completed split AC filter & coil service.'),
    makeRow(3, 'QS-DEMO-1003', 2, -2, 4, 'Cancelled', 'Demo cancelled kitchen tap inspection.', nowIso),
    makeRow(4, 'QS-DEMO-1004', 5, 1, 4, 'Upcoming', 'Demo upcoming washing machine drum check.'),
    makeRow(5, 'QS-DEMO-1005', 3, 3, 5, 'Upcoming', 'Demo upcoming smart switchboard inspection.'),
    makeRow(6, 'QS-DEMO-1006', 6, 5, 6, 'Upcoming', 'Demo upcoming tile descaling & sanitization.'),
  ];
}

function readStore(): QuickServeStore {
  try {
    const raw = localStorage.getItem(DB_STORAGE_KEY);
    if (raw) {
      const parsed = JSON.parse(raw) as QuickServeStore;
      if (parsed && parsed.seeded && Array.isArray(parsed.services)) {
        return parsed;
      }
    }
  } catch {
    // Fall through to clean idempotent seed
  }
  const initial: QuickServeStore = {
    seeded: true,
    nextBookingId: 7,
    services: SEEDED_SERVICES,
    timeSlots: SEEDED_TIME_SLOTS,
    bookings: buildDemoBookings(),
  };
  writeStore(initial);
  return initial;
}

function writeStore(store: QuickServeStore): void {
  localStorage.setItem(DB_STORAGE_KEY, JSON.stringify(store));
}

export function loadPreferences(): QuickServePreferences {
  try {
    const raw = localStorage.getItem(PREFS_STORAGE_KEY);
    if (raw) {
      const parsed = JSON.parse(raw) as QuickServePreferences;
      return {
        darkMode: Boolean(parsed.darkMode),
        bookingReminders: parsed.bookingReminders ?? true,
      };
    }
  } catch {
    // default
  }
  return { darkMode: false, bookingReminders: true };
}

export function savePreferences(prefs: QuickServePreferences): void {
  localStorage.setItem(PREFS_STORAGE_KEY, JSON.stringify(prefs));
}

export function queryServices(
  searchQuery = '',
  category = 'All',
  sortOption: SortOption = 'featured',
): ServiceRecord[] {
  const store = readStore();
  const q = searchQuery.trim().toLowerCase();

  const filtered = store.services.filter((s) => {
    if (!s.isActive) return false;
    if (category !== 'All' && s.category !== category) return false;
    if (
      q &&
      !s.name.toLowerCase().includes(q) &&
      !s.description.toLowerCase().includes(q) &&
      !s.category.toLowerCase().includes(q)
    ) {
      return false;
    }
    return true;
  });

  return [...filtered].sort((a, b) => {
    if (sortOption === 'price_asc') return a.price - b.price || a.name.localeCompare(b.name);
    if (sortOption === 'price_desc') return b.price - a.price || a.name.localeCompare(b.name);
    if (sortOption === 'alpha') return a.name.localeCompare(b.name);
    return Number(b.isFeatured) - Number(a.isFeatured) || Number(b.isPopular) - Number(a.isPopular) || a.id - b.id;
  });
}

export function queryCategories(): string[] {
  const store = readStore();
  const cats = Array.from(new Set(store.services.map((s) => s.category))).sort();
  return ['All', ...cats];
}

export function querySlotsForDate(
  bookingDate: string,
): Array<TimeSlotRecord & { isAvailable: boolean }> {
  const store = readStore();
  return store.timeSlots
    .filter((ts) => ts.isActive)
    .sort((a, b) => a.sortOrder - b.sortOrder)
    .map((slot) => {
      const occupied = store.bookings.some(
        (b) =>
          b.bookingDate === bookingDate &&
          b.timeSlotId === slot.id &&
          b.status === 'Upcoming',
      );
      return { ...slot, isAvailable: !occupied };
    });
}

export function queryAllBookings(): BookingRecord[] {
  const store = readStore();
  return [...store.bookings].sort((a, b) => {
    if (a.bookingDate !== b.bookingDate) {
      return b.bookingDate.localeCompare(a.bookingDate);
    }
    return b.id - a.id;
  });
}

export function createBookingRecord(params: {
  serviceId: number;
  bookingDate: string;
  timeSlotId: number;
  preferredReference?: string;
  notes?: string;
}): BookingRecord {
  if (!isValidBookingDate(params.bookingDate)) {
    throw new Error('Past dates cannot be booked. Choose today or a future date.');
  }

  const store = readStore();
  const service = store.services.find((s) => s.id === params.serviceId && s.isActive);
  if (!service) {
    throw new Error('Selected service is no longer available.');
  }

  const slot = store.timeSlots.find((ts) => ts.id === params.timeSlotId && ts.isActive);
  if (!slot) {
    throw new Error('Selected time slot is invalid.');
  }

  const conflict = store.bookings.some(
    (b) =>
      b.bookingDate === params.bookingDate &&
      b.timeSlotId === params.timeSlotId &&
      b.status === 'Upcoming',
  );
  if (conflict) {
    throw new Error('This time slot is already booked for the selected date. Choose another open slot.');
  }

  let reference = params.preferredReference?.trim() || generateBookingReference();
  while (store.bookings.some((b) => b.bookingReference === reference)) {
    reference = generateBookingReference();
  }

  const nowIso = new Date().toISOString();
  const created: BookingRecord = {
    id: store.nextBookingId,
    bookingReference: reference,
    serviceId: service.id,
    serviceNameSnapshot: service.name,
    bookingDate: params.bookingDate,
    timeSlotId: slot.id,
    startTimeSnapshot: slot.startTime,
    endTimeSnapshot: slot.endTime,
    priceSnapshot: service.price,
    durationSnapshot: service.durationMinutes,
    status: 'Upcoming',
    notes: params.notes?.trim() || undefined,
    isDemo: false,
    createdAt: nowIso,
    updatedAt: nowIso,
    cancelledAt: null,
  };

  store.nextBookingId += 1;
  store.bookings.push(created);
  writeStore(store);
  return created;
}

export function cancelBookingRecord(bookingId: number): BookingRecord {
  const store = readStore();
  const index = store.bookings.findIndex((b) => b.id === bookingId);
  if (index === -1) {
    throw new Error('Booking record not found.');
  }
  const existing = store.bookings[index];
  if (existing.status === 'Cancelled') {
    throw new Error('This booking has already been cancelled.');
  }
  if (existing.status !== 'Upcoming') {
    throw new Error('Only upcoming bookings can be cancelled.');
  }

  const nowIso = new Date().toISOString();
  const updated: BookingRecord = {
    ...existing,
    status: 'Cancelled',
    cancelledAt: nowIso,
    updatedAt: nowIso,
  };
  store.bookings[index] = updated;
  writeStore(store);
  return updated;
}

export function clearDemoBookingsStore(): number {
  const store = readStore();
  const before = store.bookings.length;
  store.bookings = store.bookings.filter((b) => !b.isDemo);
  writeStore(store);
  return before - store.bookings.length;
}

export function resetDemoEnvironmentStore(): void {
  const fresh: QuickServeStore = {
    seeded: true,
    nextBookingId: 7,
    services: SEEDED_SERVICES,
    timeSlots: SEEDED_TIME_SLOTS,
    bookings: buildDemoBookings(),
  };
  writeStore(fresh);
}
