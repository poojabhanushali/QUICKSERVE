import React, { useState } from 'react';
import {
  ArrowLeft,
  ArrowUpDown,
  Bath,
  Bell,
  Calendar,
  Check,
  CheckCircle2,
  ChevronLeft,
  ChevronRight,
  Clock,
  Grid2x2,
  Home,
  Info,
  Moon,
  RotateCcw,
  Search,
  ShieldCheck,
  Trash2,
  User,
  Wrench,
  X,
  XCircle,
  Zap,
} from 'lucide-react';
import {
  BookingRecord,
  BookingStatus,
  ServiceRecord,
  SortOption,
  TimeSlotRecord,
  addDays,
  cancelBookingRecord,
  clearDemoBookingsStore,
  createBookingRecord,
  formatDuration,
  formatInr,
  formatReadableDate,
  generateBookingReference,
  isValidBookingDate,
  loadPreferences,
  queryAllBookings,
  queryCategories,
  queryServices,
  querySlotsForDate,
  resetDemoEnvironmentStore,
  savePreferences,
  toStorageDate,
} from '../data/quickserveDb';

type AppScreen =
  | 'home'
  | 'all_services'
  | 'service_details'
  | 'date_selection'
  | 'time_slot_selection'
  | 'booking_review'
  | 'booking_success'
  | 'my_bookings'
  | 'booking_details'
  | 'profile';

type MainTab = 'home' | 'all_services' | 'my_bookings' | 'profile';

function ServiceThumbnail({
  service,
  className = 'w-24 h-24 rounded-xl',
}: {
  service: ServiceRecord;
  className?: string;
}) {
  const [imgFailed, setImgFailed] = useState(false);

  if (!service.imageUrl || imgFailed) {
    return (
      <div
        className={`${className} shrink-0 bg-blue-50 dark:bg-slate-800 flex items-center justify-center text-[#0F2547] dark:text-blue-300 border border-slate-200 dark:border-slate-700`}
      >
        <Bath className="w-8 h-8" />
      </div>
    );
  }

  return (
    <img
      src={service.imageUrl}
      alt={service.name}
      loading="lazy"
      decoding="async"
      width={480}
      height={358}
      referrerPolicy="no-referrer"
      onError={() => setImgFailed(true)}
      className={`${className} shrink-0 object-cover border border-slate-200 dark:border-slate-700`}
    />
  );
}

function StatusLabel({ status }: { status: BookingStatus }) {
  if (status === 'Upcoming') {
    return (
      <span className="inline-flex items-center gap-1.5 text-xs font-semibold text-blue-700 dark:text-blue-300">
        <Clock className="w-3.5 h-3.5" />
        Upcoming
      </span>
    );
  }
  if (status === 'Completed') {
    return (
      <span className="inline-flex items-center gap-1.5 text-xs font-semibold text-emerald-700 dark:text-emerald-300">
        <CheckCircle2 className="w-3.5 h-3.5" />
        Completed
      </span>
    );
  }
  return (
    <span className="inline-flex items-center gap-1.5 text-xs font-semibold text-red-700 dark:text-red-300">
      <XCircle className="w-3.5 h-3.5" />
      Cancelled
    </span>
  );
}

function ServiceCard({
  service,
  onOpenDetails,
  onBookNow,
}: {
  service: ServiceRecord;
  onOpenDetails: (service: ServiceRecord) => void;
  onBookNow: (service: ServiceRecord) => void;
}) {
  return (
    <article className="rounded-2xl bg-white dark:bg-[#131C31] border border-slate-200 dark:border-slate-800 p-4 flex gap-4 items-start hover:border-slate-300 dark:hover:border-slate-700 transition-colors">
      <button
        type="button"
        onClick={() => onOpenDetails(service)}
        className="cursor-pointer focus-visible:outline-2 focus-visible:outline-blue-600 rounded-xl"
        aria-label={`View ${service.name} details`}
      >
        <ServiceThumbnail service={service} className="w-24 h-24 sm:w-28 sm:h-28 rounded-xl" />
      </button>

      <div className="flex-1 min-w-0 flex flex-col justify-between min-h-24 sm:min-h-28">
        <div>
          <button
            type="button"
            onClick={() => onOpenDetails(service)}
            className="text-left w-full cursor-pointer"
          >
            <p className="text-xs font-semibold text-blue-700 dark:text-blue-400 truncate">
              {service.category}
            </p>
            <h3 className="text-base font-bold text-slate-900 dark:text-slate-100 truncate mt-0.5">
              {service.name}
            </h3>
            <p className="text-xs sm:text-sm text-slate-600 dark:text-slate-300 line-clamp-2 mt-1 leading-relaxed">
              {service.description}
            </p>
          </button>
        </div>

        <div className="flex items-center justify-between gap-3 mt-3 pt-2 border-t border-slate-100 dark:border-slate-800/80">
          <div className="min-w-0">
            <span className="text-base font-extrabold text-[#0F2547] dark:text-white tabular-nums">
              {formatInr(service.price)}
            </span>
            <span className="text-xs text-slate-500 dark:text-slate-400 ml-1.5">
              · {formatDuration(service.durationMinutes)}
            </span>
          </div>
          <button
            type="button"
            onClick={() => onBookNow(service)}
            className="min-h-[40px] px-4 py-2 rounded-xl bg-[#0F2547] dark:bg-blue-600 hover:bg-[#1E3A6E] dark:hover:bg-blue-500 text-white text-xs sm:text-sm font-semibold whitespace-nowrap shrink-0 transition-colors cursor-pointer"
          >
            Book Now
          </button>
        </div>
      </div>
    </article>
  );
}

export const QuickServeApp: React.FC = () => {
  const [screen, setScreen] = useState<AppScreen>('home');
  const [activeTab, setActiveTab] = useState<MainTab>('home');
  const [appDarkMode, setAppDarkMode] = useState<boolean>(() => loadPreferences().darkMode);
  const [remindersEnabled, setRemindersEnabled] = useState<boolean>(
    () => loadPreferences().bookingReminders,
  );

  // Live database-backed state
  const [services, setServices] = useState<ServiceRecord[]>(() => queryServices());
  const [categories] = useState<string[]>(() => queryCategories());
  const [bookings, setBookings] = useState<BookingRecord[]>(() => queryAllBookings());

  // Home & Services filters
  const [homeSearch, setHomeSearch] = useState('');
  const [homeCategory, setHomeCategory] = useState('All');
  const [catalogSearch, setCatalogSearch] = useState('');
  const [catalogCategory, setCatalogCategory] = useState('All');
  const [catalogSort, setCatalogSort] = useState<SortOption>('featured');
  const [bookingTab, setBookingTab] = useState<'All' | BookingStatus>('All');

  // Booking flow state
  const [selectedService, setSelectedService] = useState<ServiceRecord | null>(null);
  const [selectedDate, setSelectedDate] = useState<string>(() =>
    toStorageDate(addDays(new Date(), 1)),
  );
  const [slots, setSlots] = useState<Array<TimeSlotRecord & { isAvailable: boolean }>>(() =>
    querySlotsForDate(toStorageDate(addDays(new Date(), 1))),
  );
  const [selectedSlot, setSelectedSlot] = useState<TimeSlotRecord | null>(null);
  const [draftRef, setDraftRef] = useState<string>('');
  const [notes, setNotes] = useState('');
  const [validationMsg, setValidationMsg] = useState<string | null>(null);
  const [confirmedBooking, setConfirmedBooking] = useState<BookingRecord | null>(null);
  const [detailBooking, setDetailBooking] = useState<BookingRecord | null>(null);

  // Confirmation modal & toast state
  const [modalAction, setModalAction] = useState<
    | { type: 'cancel_booking'; booking: BookingRecord }
    | { type: 'clear_demo' }
    | { type: 'reset_demo' }
    | null
  >(null);
  const [toastMessage, setToastMessage] = useState<string | null>(null);

  const showToast = (msg: string) => {
    setToastMessage(msg);
    setTimeout(() => {
      setToastMessage((prev) => (prev === msg ? null : prev));
    }, 3200);
  };

  const refreshFromDb = (dateToRefresh = selectedDate) => {
    setServices(queryServices());
    setBookings(queryAllBookings());
    setSlots(querySlotsForDate(dateToRefresh));
  };

  const homeFilteredServices = queryServices(homeSearch, homeCategory, 'featured');
  const featuredServices = homeFilteredServices.filter((s) => s.isFeatured);
  const popularServices = homeFilteredServices.filter((s) => s.isPopular);
  const catalogFilteredServices = queryServices(catalogSearch, catalogCategory, catalogSort);

  const upcomingBookings = bookings.filter((b) => b.status === 'Upcoming');
  const todayStr = toStorageDate(new Date());
  const nextUpcoming = [...upcomingBookings]
    .filter((b) => b.bookingDate >= todayStr)
    .sort((a, b) => a.bookingDate.localeCompare(b.bookingDate) || a.timeSlotId - b.timeSlotId)[0];

  const openServiceDetails = (service: ServiceRecord) => {
    setSelectedService(service);
    setValidationMsg(null);
    setScreen('service_details');
  };

  const startBooking = (service: ServiceRecord) => {
    const tomorrow = toStorageDate(addDays(new Date(), 1));
    setSelectedService(service);
    setSelectedDate(tomorrow);
    setSlots(querySlotsForDate(tomorrow));
    setSelectedSlot(null);
    setDraftRef(generateBookingReference());
    setNotes('');
    setValidationMsg(null);
    setScreen('date_selection');
  };

  const handleSelectDate = (nextDate: string) => {
    if (!isValidBookingDate(nextDate)) {
      setValidationMsg('Past dates cannot be booked. Choose today or a future date.');
      return;
    }
    setValidationMsg(null);
    setSelectedDate(nextDate);
    setSelectedSlot(null);
    setSlots(querySlotsForDate(nextDate));
  };

  const stepDate = (delta: number) => {
    const [y, m, d] = selectedDate.split('-').map(Number);
    const next = toStorageDate(addDays(new Date(y, m - 1, d), delta));
    handleSelectDate(next);
  };

  const handleConfirmBooking = () => {
    if (!selectedService || !selectedSlot) {
      setValidationMsg('Select a service, valid date, and available time slot first.');
      return;
    }
    try {
      const created = createBookingRecord({
        serviceId: selectedService.id,
        bookingDate: selectedDate,
        timeSlotId: selectedSlot.id,
        preferredReference: draftRef,
        notes,
      });
      setConfirmedBooking(created);
      refreshFromDb(selectedDate);
      setValidationMsg(null);
      setScreen('booking_success');
    } catch (err) {
      setValidationMsg(err instanceof Error ? err.message : 'Unable to save booking.');
    }
  };

  const handleConfirmCancelBooking = (booking: BookingRecord) => {
    try {
      const updated = cancelBookingRecord(booking.id);
      setDetailBooking(updated);
      refreshFromDb(updated.bookingDate);
      setModalAction(null);
      showToast('Booking cancelled. Time slot availability has been restored.');
    } catch (err) {
      setModalAction(null);
      showToast(err instanceof Error ? err.message : 'Unable to cancel booking.');
    }
  };

  const toggleDarkMode = (next: boolean) => {
    setAppDarkMode(next);
    savePreferences({ darkMode: next, bookingReminders: remindersEnabled });
  };

  const toggleReminders = (next: boolean) => {
    setRemindersEnabled(next);
    savePreferences({ darkMode: appDarkMode, bookingReminders: next });
  };

  const switchMainTab = (tab: MainTab) => {
    setActiveTab(tab);
    setScreen(tab);
    setValidationMsg(null);
    window.scrollTo({ top: 0, behavior: 'smooth' });
  };

  const showBottomNav =
    screen === 'home' ||
    screen === 'all_services' ||
    screen === 'my_bookings' ||
    screen === 'profile';

  const isFilteringHome = homeSearch.trim().length > 0 || homeCategory !== 'All';

  return (
    <div className={appDarkMode ? 'dark' : ''}>
      <div className="min-h-[calc(100vh-3rem)] bg-[#F8FAFC] dark:bg-[#0B1120] text-slate-900 dark:text-slate-100 transition-colors">
        <div className="max-w-4xl mx-auto w-full min-h-[calc(100vh-3rem)] flex flex-col">
          {/* Main Screen Content */}
          <div className={`flex-1 px-4 sm:px-6 py-5 sm:py-6 ${showBottomNav ? 'pb-24' : 'pb-28'}`}>
            {/* HOME SCREEN */}
            {screen === 'home' && (
              <div className="space-y-6">
                {/* Welcome & Branding Hero + Upcoming Booking Summary */}
                <div className="grid grid-cols-1 md:grid-cols-12 gap-4 items-stretch">
                  <section className="md:col-span-7 rounded-2xl bg-[#0F2547] dark:bg-[#131C31] dark:border dark:border-slate-800 text-white p-5 sm:p-6 flex flex-col justify-between">
                    <div>
                      <div className="flex items-center gap-2.5">
                        <div className="w-9 h-9 rounded-xl bg-white/15 flex items-center justify-center">
                          <Wrench className="w-4 h-4 text-blue-200" />
                        </div>
                        <span className="text-sm font-semibold text-blue-200">
                          QuickServe · Reliable Services, Right on Time
                        </span>
                      </div>
                      <h1 className="text-xl sm:text-2xl font-extrabold tracking-tight mt-3 leading-snug">
                        Welcome back! Book trusted home professionals in seconds.
                      </h1>
                    </div>

                    <div className="flex flex-wrap items-center gap-3 mt-5">
                      <button
                        type="button"
                        onClick={() => services[0] && startBooking(services[0])}
                        className="min-h-[44px] inline-flex items-center gap-2 px-5 py-2.5 rounded-xl bg-blue-600 hover:bg-blue-500 text-white text-sm font-semibold transition-colors cursor-pointer"
                      >
                        <Zap className="w-4 h-4" />
                        Book a Service
                      </button>
                      <button
                        type="button"
                        onClick={() => switchMainTab('all_services')}
                        className="min-h-[44px] px-4 py-2.5 rounded-xl border border-white/25 hover:bg-white/10 text-sm font-semibold text-white transition-colors cursor-pointer"
                      >
                        Browse All
                      </button>
                    </div>
                  </section>

                  <button
                    type="button"
                    onClick={() => {
                      if (nextUpcoming) {
                        setDetailBooking(nextUpcoming);
                        setScreen('booking_details');
                      } else {
                        switchMainTab('my_bookings');
                      }
                    }}
                    className="md:col-span-5 text-left rounded-2xl bg-white dark:bg-[#131C31] border border-slate-200 dark:border-slate-800 p-5 flex flex-col justify-between hover:border-blue-300 dark:hover:border-blue-700 transition-colors cursor-pointer"
                  >
                    <div className="flex items-center justify-between gap-2">
                      <span className="text-xs font-bold uppercase tracking-wider text-slate-500 dark:text-slate-400">
                        Upcoming Booking
                      </span>
                      <span className="text-xs font-semibold text-blue-700 dark:text-blue-400 tabular-nums">
                        {upcomingBookings.length} Active
                      </span>
                    </div>

                    {nextUpcoming ? (
                      <div className="my-3">
                        <p className="text-lg font-extrabold text-slate-900 dark:text-white truncate">
                          {nextUpcoming.serviceNameSnapshot}
                        </p>
                        <p className="text-sm text-slate-600 dark:text-slate-300 mt-1">
                          {formatReadableDate(nextUpcoming.bookingDate)}
                        </p>
                        <p className="text-xs text-slate-500 dark:text-slate-400 mt-0.5">
                          {nextUpcoming.startTimeSnapshot} – {nextUpcoming.endTimeSnapshot}
                        </p>
                      </div>
                    ) : (
                      <div className="my-3">
                        <p className="text-base font-bold text-slate-900 dark:text-white">
                          No upcoming appointments
                        </p>
                        <p className="text-xs text-slate-500 dark:text-slate-400 mt-1">
                          Tap to view your booking history or schedule a service.
                        </p>
                      </div>
                    )}

                    <div className="flex items-center justify-between pt-3 border-t border-slate-100 dark:border-slate-800 text-xs font-semibold text-blue-700 dark:text-blue-400">
                      <span>{nextUpcoming ? 'View Appointment' : 'Open My Bookings'}</span>
                      <ChevronRight className="w-4 h-4" />
                    </div>
                  </button>
                </div>

                {/* Search & Categories */}
                <div className="space-y-3">
                  <div className="relative">
                    <Search className="w-4 h-4 text-slate-400 absolute left-3.5 top-1/2 -translate-y-1/2" />
                    <input
                      type="text"
                      value={homeSearch}
                      onChange={(e) => setHomeSearch(e.target.value)}
                      placeholder="Search home cleaning, AC repair, plumbing, painting..."
                      className="w-full min-h-[46px] pl-10 pr-10 py-2.5 text-sm rounded-xl bg-white dark:bg-[#131C31] border border-slate-200 dark:border-slate-800 focus:outline-none focus:border-blue-500"
                    />
                    {homeSearch && (
                      <button
                        type="button"
                        onClick={() => setHomeSearch('')}
                        aria-label="Clear search"
                        className="absolute right-3 top-1/2 -translate-y-1/2 p-1 text-slate-400 hover:text-slate-600 cursor-pointer"
                      >
                        <X className="w-4 h-4" />
                      </button>
                    )}
                  </div>

                  <div className="flex flex-wrap gap-2">
                    {categories.map((cat) => (
                      <button
                        key={cat}
                        type="button"
                        onClick={() => setHomeCategory(cat)}
                        className={`min-h-[38px] px-3.5 py-1.5 rounded-xl text-xs font-semibold transition-colors cursor-pointer ${
                          homeCategory === cat
                            ? 'bg-[#0F2547] dark:bg-blue-600 text-white'
                            : 'bg-white dark:bg-[#131C31] border border-slate-200 dark:border-slate-800 text-slate-700 dark:text-slate-300 hover:border-slate-300'
                        }`}
                      >
                        {cat}
                      </button>
                    ))}
                  </div>
                </div>

                {/* Filtered or Featured/Popular Sections */}
                {homeFilteredServices.length === 0 ? (
                  <div className="rounded-2xl bg-white dark:bg-[#131C31] border border-slate-200 dark:border-slate-800 p-8 text-center">
                    <p className="text-base font-bold">No matching services</p>
                    <p className="text-sm text-slate-500 dark:text-slate-400 mt-1">
                      Try clearing your search or choosing another category.
                    </p>
                    <button
                      type="button"
                      onClick={() => {
                        setHomeSearch('');
                        setHomeCategory('All');
                      }}
                      className="mt-4 min-h-[42px] px-4 py-2 rounded-xl border border-slate-300 dark:border-slate-700 text-xs font-semibold cursor-pointer"
                    >
                      Reset Filters
                    </button>
                  </div>
                ) : isFilteringHome ? (
                  <section className="space-y-3">
                    <div className="flex items-center justify-between">
                      <h2 className="text-base font-bold">
                        Matching Services ({homeFilteredServices.length})
                      </h2>
                      <button
                        type="button"
                        onClick={() => {
                          setHomeSearch('');
                          setHomeCategory('All');
                        }}
                        className="text-xs font-semibold text-blue-700 dark:text-blue-400 cursor-pointer"
                      >
                        Clear Filter
                      </button>
                    </div>
                    <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                      {homeFilteredServices.map((svc) => (
                        <ServiceCard
                          key={svc.id}
                          service={svc}
                          onOpenDetails={openServiceDetails}
                          onBookNow={startBooking}
                        />
                      ))}
                    </div>
                  </section>
                ) : (
                  <div className="space-y-6">
                    <section className="space-y-3">
                      <div className="flex items-center justify-between">
                        <h2 className="text-base sm:text-lg font-bold">Featured Services</h2>
                        <button
                          type="button"
                          onClick={() => switchMainTab('all_services')}
                          className="text-xs sm:text-sm font-semibold text-blue-700 dark:text-blue-400 cursor-pointer"
                        >
                          See All
                        </button>
                      </div>
                      <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                        {featuredServices.map((svc) => (
                          <ServiceCard
                            key={svc.id}
                            service={svc}
                            onOpenDetails={openServiceDetails}
                            onBookNow={startBooking}
                          />
                        ))}
                      </div>
                    </section>

                    <section className="space-y-3">
                      <div className="flex items-center justify-between">
                        <h2 className="text-base sm:text-lg font-bold">Popular Services</h2>
                        <button
                          type="button"
                          onClick={() => switchMainTab('all_services')}
                          className="text-xs sm:text-sm font-semibold text-blue-700 dark:text-blue-400 cursor-pointer"
                        >
                          Explore Catalog
                        </button>
                      </div>
                      <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                        {popularServices.map((svc) => (
                          <ServiceCard
                            key={svc.id}
                            service={svc}
                            onOpenDetails={openServiceDetails}
                            onBookNow={startBooking}
                          />
                        ))}
                      </div>
                    </section>
                  </div>
                )}
              </div>
            )}

            {/* ALL SERVICES SCREEN */}
            {screen === 'all_services' && (
              <div className="space-y-5">
                <div className="flex flex-wrap items-center justify-between gap-3">
                  <div>
                    <h1 className="text-xl sm:text-2xl font-extrabold">All Services</h1>
                    <p className="text-xs sm:text-sm text-slate-500 dark:text-slate-400 mt-0.5">
                      {catalogFilteredServices.length} home services available for booking
                    </p>
                  </div>
                  <div className="flex items-center gap-2 rounded-xl bg-white dark:bg-[#131C31] border border-slate-200 dark:border-slate-800 px-3 py-2">
                    <ArrowUpDown className="w-4 h-4 text-slate-500" />
                    <select
                      value={catalogSort}
                      onChange={(e) => setCatalogSort(e.target.value as SortOption)}
                      aria-label="Sort services"
                      className="text-xs sm:text-sm font-semibold bg-transparent focus:outline-none cursor-pointer"
                    >
                      <option value="featured">Featured</option>
                      <option value="price_asc">Price: Low to High</option>
                      <option value="price_desc">Price: High to Low</option>
                      <option value="alpha">Alphabetical (A–Z)</option>
                    </select>
                  </div>
                </div>

                <div className="space-y-3">
                  <div className="relative">
                    <Search className="w-4 h-4 text-slate-400 absolute left-3.5 top-1/2 -translate-y-1/2" />
                    <input
                      type="text"
                      value={catalogSearch}
                      onChange={(e) => setCatalogSearch(e.target.value)}
                      placeholder="Search services by name, description, or category..."
                      className="w-full min-h-[46px] pl-10 pr-10 py-2.5 text-sm rounded-xl bg-white dark:bg-[#131C31] border border-slate-200 dark:border-slate-800 focus:outline-none focus:border-blue-500"
                    />
                    {catalogSearch && (
                      <button
                        type="button"
                        onClick={() => setCatalogSearch('')}
                        aria-label="Clear search"
                        className="absolute right-3 top-1/2 -translate-y-1/2 p-1 text-slate-400 hover:text-slate-600 cursor-pointer"
                      >
                        <X className="w-4 h-4" />
                      </button>
                    )}
                  </div>

                  <div className="flex flex-wrap gap-2">
                    {categories.map((cat) => (
                      <button
                        key={cat}
                        type="button"
                        onClick={() => setCatalogCategory(cat)}
                        className={`min-h-[38px] px-3.5 py-1.5 rounded-xl text-xs font-semibold transition-colors cursor-pointer ${
                          catalogCategory === cat
                            ? 'bg-[#0F2547] dark:bg-blue-600 text-white'
                            : 'bg-white dark:bg-[#131C31] border border-slate-200 dark:border-slate-800 text-slate-700 dark:text-slate-300'
                        }`}
                      >
                        {cat}
                      </button>
                    ))}
                  </div>
                </div>

                {catalogFilteredServices.length === 0 ? (
                  <div className="rounded-2xl bg-white dark:bg-[#131C31] border border-slate-200 dark:border-slate-800 p-8 text-center">
                    <p className="text-base font-bold">No services found</p>
                    <p className="text-sm text-slate-500 dark:text-slate-400 mt-1">
                      Try clearing your search or switching category filters.
                    </p>
                    <button
                      type="button"
                      onClick={() => {
                        setCatalogSearch('');
                        setCatalogCategory('All');
                        setCatalogSort('featured');
                      }}
                      className="mt-4 min-h-[42px] px-4 py-2 rounded-xl border border-slate-300 dark:border-slate-700 text-xs font-semibold cursor-pointer"
                    >
                      Reset Filters
                    </button>
                  </div>
                ) : (
                  <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                    {catalogFilteredServices.map((svc) => (
                      <ServiceCard
                        key={svc.id}
                        service={svc}
                        onOpenDetails={openServiceDetails}
                        onBookNow={startBooking}
                      />
                    ))}
                  </div>
                )}
              </div>
            )}

            {/* SERVICE DETAILS SCREEN */}
            {screen === 'service_details' && selectedService && (
              <div className="space-y-5 max-w-2xl mx-auto">
                <div className="flex items-center gap-3">
                  <button
                    type="button"
                    onClick={() => switchMainTab(activeTab)}
                    className="min-h-[44px] min-w-[44px] rounded-xl bg-white dark:bg-[#131C31] border border-slate-200 dark:border-slate-800 flex items-center justify-center hover:bg-slate-50 dark:hover:bg-slate-800 cursor-pointer"
                    aria-label="Back"
                  >
                    <ArrowLeft className="w-5 h-5" />
                  </button>
                  <h1 className="text-xl font-extrabold">Service Details</h1>
                </div>

                <ServiceThumbnail
                  service={selectedService}
                  className="w-full h-56 sm:h-72 rounded-2xl"
                />

                <div className="flex items-start justify-between gap-4">
                  <div>
                    <p className="text-xs font-semibold text-blue-700 dark:text-blue-400">
                      {selectedService.category}
                    </p>
                    <h2 className="text-2xl font-extrabold mt-0.5">{selectedService.name}</h2>
                  </div>
                  <p className="text-2xl font-extrabold text-[#0F2547] dark:text-white tabular-nums">
                    {formatInr(selectedService.price)}
                  </p>
                </div>

                <div className="rounded-2xl bg-white dark:bg-[#131C31] border border-slate-200 dark:border-slate-800 p-4 divide-y divide-slate-100 dark:divide-slate-800 text-sm">
                  <div className="py-2.5 flex justify-between">
                    <span className="text-slate-500 dark:text-slate-400">Estimated Duration</span>
                    <span className="font-bold">{formatDuration(selectedService.durationMinutes)}</span>
                  </div>
                  <div className="py-2.5 flex justify-between">
                    <span className="text-slate-500 dark:text-slate-400">Availability</span>
                    <span className="font-bold text-emerald-700 dark:text-emerald-400">
                      Available for Booking
                    </span>
                  </div>
                  <div className="py-2.5 flex justify-between">
                    <span className="text-slate-500 dark:text-slate-400">Category</span>
                    <span className="font-semibold">{selectedService.category}</span>
                  </div>
                </div>

                <div className="rounded-2xl bg-white dark:bg-[#131C31] border border-slate-200 dark:border-slate-800 p-4 space-y-2">
                  <h3 className="text-sm font-bold">What is Included</h3>
                  <p className="text-sm leading-relaxed text-slate-600 dark:text-slate-300">
                    {selectedService.description}
                  </p>
                </div>
              </div>
            )}

            {/* BOOKING STEP 1: DATE SELECTION */}
            {screen === 'date_selection' && selectedService && (
              <div className="space-y-5 max-w-2xl mx-auto">
                <div className="flex items-center gap-3">
                  <button
                    type="button"
                    onClick={() => setScreen('service_details')}
                    className="min-h-[44px] min-w-[44px] rounded-xl bg-white dark:bg-[#131C31] border border-slate-200 dark:border-slate-800 flex items-center justify-center hover:bg-slate-50 dark:hover:bg-slate-800 cursor-pointer"
                    aria-label="Back"
                  >
                    <ArrowLeft className="w-5 h-5" />
                  </button>
                  <div>
                    <h1 className="text-xl font-extrabold">Select Date</h1>
                    <p className="text-xs text-slate-500 dark:text-slate-400">
                      Step 1 of 3 · Date · Time · Review
                    </p>
                  </div>
                </div>

                <div className="rounded-2xl bg-white dark:bg-[#131C31] border border-slate-200 dark:border-slate-800 p-4 flex items-center justify-between gap-4">
                  <div>
                    <p className="text-sm font-bold">{selectedService.name}</p>
                    <p className="text-xs text-slate-500 dark:text-slate-400">
                      {formatDuration(selectedService.durationMinutes)}
                    </p>
                  </div>
                  <span className="text-base font-extrabold tabular-nums">
                    {formatInr(selectedService.price)}
                  </span>
                </div>

                <div className="rounded-2xl bg-white dark:bg-[#131C31] border border-slate-200 dark:border-slate-800 p-5 space-y-4">
                  <div className="flex items-center justify-between">
                    <div>
                      <p className="text-xs font-semibold text-slate-500 dark:text-slate-400">
                        Selected Service Date
                      </p>
                      <p className="text-lg font-extrabold text-[#0F2547] dark:text-blue-300 mt-0.5">
                        {formatReadableDate(selectedDate)}
                      </p>
                    </div>
                    <div className="flex items-center gap-1.5">
                      <button
                        type="button"
                        onClick={() => stepDate(-1)}
                        className="min-h-[40px] min-w-[40px] rounded-xl border border-slate-200 dark:border-slate-700 flex items-center justify-center hover:bg-slate-50 dark:hover:bg-slate-800 cursor-pointer"
                        aria-label="Previous day"
                      >
                        <ChevronLeft className="w-4 h-4" />
                      </button>
                      <button
                        type="button"
                        onClick={() => stepDate(1)}
                        className="min-h-[40px] min-w-[40px] rounded-xl border border-slate-200 dark:border-slate-700 flex items-center justify-center hover:bg-slate-50 dark:hover:bg-slate-800 cursor-pointer"
                        aria-label="Next day"
                      >
                        <ChevronRight className="w-4 h-4" />
                      </button>
                    </div>
                  </div>

                  <div className="flex flex-wrap gap-2">
                    {[
                      { label: 'Today', offset: 0 },
                      { label: 'Tomorrow', offset: 1 },
                      { label: 'In 2 Days', offset: 2 },
                      { label: 'In 3 Days', offset: 3 },
                    ].map((preset) => {
                      const target = toStorageDate(addDays(new Date(), preset.offset));
                      return (
                        <button
                          key={preset.label}
                          type="button"
                          onClick={() => handleSelectDate(target)}
                          className={`min-h-[40px] px-3.5 py-2 rounded-xl text-xs font-semibold transition-colors cursor-pointer ${
                            selectedDate === target
                              ? 'bg-[#0F2547] dark:bg-blue-600 text-white'
                              : 'bg-slate-100 dark:bg-slate-800 text-slate-700 dark:text-slate-300'
                          }`}
                        >
                          {preset.label}
                        </button>
                      );
                    })}
                  </div>

                  <div>
                    <label className="block text-xs font-semibold text-slate-500 dark:text-slate-400 mb-1.5">
                      Choose any upcoming date
                    </label>
                    <input
                      type="date"
                      value={selectedDate}
                      min={todayStr}
                      onChange={(e) => handleSelectDate(e.target.value)}
                      className="w-full min-h-[46px] px-3.5 py-2.5 rounded-xl border border-slate-200 dark:border-slate-700 bg-slate-50 dark:bg-slate-900 text-sm font-medium"
                    />
                  </div>
                </div>

                {validationMsg && (
                  <div className="rounded-xl bg-red-50 dark:bg-red-950/60 border border-red-200 dark:border-red-900 p-3.5 text-xs sm:text-sm font-semibold text-red-700 dark:text-red-300">
                    {validationMsg}
                  </div>
                )}
              </div>
            )}

            {/* BOOKING STEP 2: TIME SLOT SELECTION */}
            {screen === 'time_slot_selection' && selectedService && (
              <div className="space-y-5 max-w-2xl mx-auto">
                <div className="flex items-center gap-3">
                  <button
                    type="button"
                    onClick={() => setScreen('date_selection')}
                    className="min-h-[44px] min-w-[44px] rounded-xl bg-white dark:bg-[#131C31] border border-slate-200 dark:border-slate-800 flex items-center justify-center hover:bg-slate-50 dark:hover:bg-slate-800 cursor-pointer"
                    aria-label="Back"
                  >
                    <ArrowLeft className="w-5 h-5" />
                  </button>
                  <div>
                    <h1 className="text-xl font-extrabold">Select Time Slot</h1>
                    <p className="text-xs text-slate-500 dark:text-slate-400">
                      Step 2 of 3 · {formatReadableDate(selectedDate)}
                    </p>
                  </div>
                </div>

                <div className="rounded-2xl bg-white dark:bg-[#131C31] border border-slate-200 dark:border-slate-800 p-4 flex items-center justify-between gap-4">
                  <div>
                    <p className="text-sm font-bold">{selectedService.name}</p>
                    <p className="text-xs text-slate-500 dark:text-slate-400">
                      {slots.filter((s) => s.isAvailable).length} of {slots.length} windows open
                    </p>
                  </div>
                  <span className="text-base font-extrabold tabular-nums">
                    {formatInr(selectedService.price)}
                  </span>
                </div>

                {validationMsg && (
                  <div className="rounded-xl bg-red-50 dark:bg-red-950/60 border border-red-200 dark:border-red-900 p-3.5 text-xs sm:text-sm font-semibold text-red-700 dark:text-red-300">
                    {validationMsg}
                  </div>
                )}

                <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                  {slots.map((slot) => {
                    const isSelected = selectedSlot?.id === slot.id;
                    return (
                      <button
                        key={slot.id}
                        type="button"
                        onClick={() => {
                          if (!slot.isAvailable) {
                            setValidationMsg(
                              `${slot.startTime} – ${slot.endTime} is already booked on this date. Select an available slot.`,
                            );
                            return;
                          }
                          setValidationMsg(null);
                          setSelectedSlot(slot);
                        }}
                        className={`min-h-[64px] text-left rounded-2xl px-4 py-3.5 border transition-colors flex items-center justify-between gap-2 cursor-pointer ${
                          !slot.isAvailable
                            ? 'bg-slate-100 dark:bg-slate-900 border-slate-200 dark:border-slate-800 opacity-70'
                            : isSelected
                              ? 'bg-[#0F2547] dark:bg-blue-600 border-[#0F2547] dark:border-blue-500 text-white'
                              : 'bg-white dark:bg-[#131C31] border-slate-200 dark:border-slate-800 hover:border-blue-300'
                        }`}
                      >
                        <div>
                          <p
                            className={`text-sm font-bold tabular-nums ${
                              !slot.isAvailable ? 'line-through text-slate-500' : ''
                            }`}
                          >
                            {slot.startTime} – {slot.endTime}
                          </p>
                          <p
                            className={`text-xs font-semibold mt-0.5 ${
                              !slot.isAvailable
                                ? 'text-red-600 dark:text-red-400'
                                : isSelected
                                  ? 'text-blue-200'
                                  : 'text-emerald-700 dark:text-emerald-400'
                            }`}
                          >
                            {!slot.isAvailable
                              ? 'Unavailable'
                              : isSelected
                                ? 'Selected Window'
                                : 'Available'}
                          </p>
                        </div>
                        {isSelected && <Check className="w-5 h-5 shrink-0" />}
                      </button>
                    );
                  })}
                </div>
              </div>
            )}

            {/* BOOKING STEP 3: REVIEW & CONFIRM */}
            {screen === 'booking_review' && selectedService && selectedSlot && (
              <div className="space-y-5 max-w-2xl mx-auto">
                <div className="flex items-center gap-3">
                  <button
                    type="button"
                    onClick={() => setScreen('time_slot_selection')}
                    className="min-h-[44px] min-w-[44px] rounded-xl bg-white dark:bg-[#131C31] border border-slate-200 dark:border-slate-800 flex items-center justify-center hover:bg-slate-50 dark:hover:bg-slate-800 cursor-pointer"
                    aria-label="Back"
                  >
                    <ArrowLeft className="w-5 h-5" />
                  </button>
                  <div>
                    <h1 className="text-xl font-extrabold">Review Booking</h1>
                    <p className="text-xs text-slate-500 dark:text-slate-400">
                      Step 3 of 3 · Confirm your service details
                    </p>
                  </div>
                </div>

                <div className="rounded-2xl bg-white dark:bg-[#131C31] border border-slate-200 dark:border-slate-800 p-5 space-y-3 text-sm">
                  <div>
                    <p className="text-xs text-slate-500 dark:text-slate-400">Booking Reference</p>
                    <p className="font-mono text-base font-bold text-[#0F2547] dark:text-blue-300 mt-0.5">
                      {draftRef}
                    </p>
                  </div>
                  <div className="border-t border-slate-100 dark:border-slate-800 pt-3 flex justify-between">
                    <span className="text-slate-500 dark:text-slate-400">Service</span>
                    <span className="font-bold">{selectedService.name}</span>
                  </div>
                  <div className="flex justify-between">
                    <span className="text-slate-500 dark:text-slate-400">Date</span>
                    <span className="font-semibold">{formatReadableDate(selectedDate)}</span>
                  </div>
                  <div className="flex justify-between">
                    <span className="text-slate-500 dark:text-slate-400">Time Slot</span>
                    <span className="font-semibold">
                      {selectedSlot.startTime} – {selectedSlot.endTime}
                    </span>
                  </div>
                  <div className="flex justify-between">
                    <span className="text-slate-500 dark:text-slate-400">Estimated Duration</span>
                    <span className="font-semibold">
                      {formatDuration(selectedService.durationMinutes)}
                    </span>
                  </div>
                  <div className="border-t border-slate-100 dark:border-slate-800 pt-3 flex justify-between items-center">
                    <span className="font-bold text-base">Total Price</span>
                    <span className="font-extrabold text-xl tabular-nums">
                      {formatInr(selectedService.price)}
                    </span>
                  </div>
                </div>

                <div>
                  <label className="block text-sm font-bold mb-1.5">
                    Service Notes (Optional)
                  </label>
                  <textarea
                    rows={3}
                    value={notes}
                    onChange={(e) => setNotes(e.target.value)}
                    placeholder="Add gate instructions, appliance model, or preferred focus area..."
                    className="w-full p-3.5 rounded-xl bg-white dark:bg-[#131C31] border border-slate-200 dark:border-slate-800 text-sm focus:outline-none focus:border-blue-500"
                  />
                </div>

                {validationMsg && (
                  <div className="rounded-xl bg-red-50 dark:bg-red-950/60 border border-red-200 dark:border-red-900 p-3.5 text-xs sm:text-sm font-semibold text-red-700 dark:text-red-300">
                    {validationMsg}
                  </div>
                )}
              </div>
            )}

            {/* BOOKING SUCCESS SCREEN */}
            {screen === 'booking_success' && confirmedBooking && (
              <div className="space-y-6 max-w-xl mx-auto pt-4">
                <div className="text-center">
                  <div className="w-16 h-16 mx-auto rounded-full bg-emerald-100 dark:bg-emerald-900/50 text-emerald-700 dark:text-emerald-300 flex items-center justify-center">
                    <Check className="w-8 h-8" />
                  </div>
                  <h1 className="text-2xl font-extrabold mt-4">Booking Confirmed!</h1>
                  <p className="text-sm text-slate-600 dark:text-slate-300 mt-1.5">
                    Your service appointment has been scheduled and your time slot is reserved.
                  </p>
                </div>

                <div className="rounded-2xl bg-white dark:bg-[#131C31] border border-slate-200 dark:border-slate-800 p-5 space-y-3 text-sm">
                  <div className="flex justify-between items-center">
                    <div>
                      <p className="text-xs text-slate-500 dark:text-slate-400">Booking ID</p>
                      <p className="font-mono font-bold text-base text-[#0F2547] dark:text-blue-300">
                        {confirmedBooking.bookingReference}
                      </p>
                    </div>
                    <StatusLabel status={confirmedBooking.status} />
                  </div>
                  <div className="border-t border-slate-100 dark:border-slate-800 pt-3 flex justify-between">
                    <span className="text-slate-500 dark:text-slate-400">Service</span>
                    <span className="font-bold">{confirmedBooking.serviceNameSnapshot}</span>
                  </div>
                  <div className="flex justify-between">
                    <span className="text-slate-500 dark:text-slate-400">Date</span>
                    <span className="font-semibold">
                      {formatReadableDate(confirmedBooking.bookingDate)}
                    </span>
                  </div>
                  <div className="flex justify-between">
                    <span className="text-slate-500 dark:text-slate-400">Time</span>
                    <span className="font-semibold">
                      {confirmedBooking.startTimeSnapshot} – {confirmedBooking.endTimeSnapshot}
                    </span>
                  </div>
                  <div className="border-t border-slate-100 dark:border-slate-800 pt-3 flex justify-between font-bold text-base">
                    <span>Total Price</span>
                    <span className="tabular-nums">
                      {formatInr(confirmedBooking.priceSnapshot)}
                    </span>
                  </div>
                </div>

                <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                  <button
                    type="button"
                    onClick={() => switchMainTab('my_bookings')}
                    className="min-h-[46px] rounded-xl bg-[#0F2547] dark:bg-blue-600 text-white text-sm font-semibold cursor-pointer"
                  >
                    View My Bookings
                  </button>
                  <button
                    type="button"
                    onClick={() => switchMainTab('home')}
                    className="min-h-[46px] rounded-xl border border-slate-300 dark:border-slate-700 text-sm font-semibold cursor-pointer"
                  >
                    Back to Home
                  </button>
                </div>
              </div>
            )}

            {/* MY BOOKINGS SCREEN */}
            {screen === 'my_bookings' && (
              <div className="space-y-5">
                <div>
                  <h1 className="text-xl sm:text-2xl font-extrabold">My Bookings</h1>
                  <p className="text-xs sm:text-sm text-slate-500 dark:text-slate-400 mt-0.5">
                    Manage upcoming appointments and view past service history
                  </p>
                </div>

                <div className="grid grid-cols-4 gap-1.5 bg-slate-200/70 dark:bg-slate-800/80 p-1 rounded-xl">
                  {(['All', 'Upcoming', 'Completed', 'Cancelled'] as const).map((tab) => {
                    const count =
                      tab === 'All'
                        ? bookings.length
                        : bookings.filter((b) => b.status === tab).length;
                    return (
                      <button
                        key={tab}
                        type="button"
                        onClick={() => setBookingTab(tab)}
                        className={`min-h-[40px] px-2 rounded-lg text-xs font-bold transition-colors tabular-nums cursor-pointer ${
                          bookingTab === tab
                            ? 'bg-white dark:bg-[#131C31] text-slate-900 dark:text-white shadow-xs'
                            : 'text-slate-600 dark:text-slate-400 hover:text-slate-900 dark:hover:text-slate-200'
                        }`}
                      >
                        {tab} ({count})
                      </button>
                    );
                  })}
                </div>

                {bookings.filter((b) => bookingTab === 'All' || b.status === bookingTab).length ===
                0 ? (
                  <div className="rounded-2xl bg-white dark:bg-[#131C31] border border-slate-200 dark:border-slate-800 p-8 text-center">
                    <p className="text-base font-bold">No {bookingTab.toLowerCase()} bookings</p>
                    <p className="text-sm text-slate-500 dark:text-slate-400 mt-1">
                      Book a service from Home or Services to see it listed here.
                    </p>
                  </div>
                ) : (
                  <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                    {bookings
                      .filter((b) => bookingTab === 'All' || b.status === bookingTab)
                      .map((b) => (
                        <div
                          key={b.id}
                          className="rounded-2xl bg-white dark:bg-[#131C31] border border-slate-200 dark:border-slate-800 p-4 flex flex-col justify-between gap-3"
                        >
                          <div>
                            <div className="flex items-center justify-between gap-2">
                              <span className="font-mono text-xs font-bold text-slate-500 dark:text-slate-400">
                                {b.bookingReference}
                              </span>
                              <StatusLabel status={b.status} />
                            </div>
                            <h3 className="text-base font-bold mt-2">{b.serviceNameSnapshot}</h3>
                            <p className="text-xs sm:text-sm text-slate-600 dark:text-slate-300 mt-1">
                              {formatReadableDate(b.bookingDate)} · {b.startTimeSnapshot} –{' '}
                              {b.endTimeSnapshot}
                            </p>
                          </div>

                          <div className="flex items-center justify-between gap-3 pt-3 border-t border-slate-100 dark:border-slate-800">
                            <span className="text-base font-extrabold tabular-nums">
                              {formatInr(b.priceSnapshot)}
                            </span>
                            <div className="flex items-center gap-2">
                              {b.status === 'Upcoming' && (
                                <button
                                  type="button"
                                  onClick={() =>
                                    setModalAction({ type: 'cancel_booking', booking: b })
                                  }
                                  className="min-h-[36px] px-3 py-1.5 rounded-lg border border-red-200 dark:border-red-900 text-xs font-semibold text-red-600 dark:text-red-400 hover:bg-red-50 dark:hover:bg-red-950/40 cursor-pointer"
                                >
                                  Cancel
                                </button>
                              )}
                              <button
                                type="button"
                                onClick={() => {
                                  setDetailBooking(b);
                                  setScreen('booking_details');
                                }}
                                className="min-h-[36px] px-3 py-1.5 rounded-lg bg-slate-100 dark:bg-slate-800 text-xs font-semibold text-[#0F2547] dark:text-blue-300 hover:bg-slate-200 dark:hover:bg-slate-700 cursor-pointer"
                              >
                                Details
                              </button>
                            </div>
                          </div>
                        </div>
                      ))}
                  </div>
                )}
              </div>
            )}

            {/* BOOKING DETAILS SCREEN */}
            {screen === 'booking_details' && detailBooking && (
              <div className="space-y-5 max-w-2xl mx-auto">
                <div className="flex items-center gap-3">
                  <button
                    type="button"
                    onClick={() => switchMainTab('my_bookings')}
                    className="min-h-[44px] min-w-[44px] rounded-xl bg-white dark:bg-[#131C31] border border-slate-200 dark:border-slate-800 flex items-center justify-center hover:bg-slate-50 dark:hover:bg-slate-800 cursor-pointer"
                    aria-label="Back"
                  >
                    <ArrowLeft className="w-5 h-5" />
                  </button>
                  <h1 className="text-xl font-extrabold">Booking Details</h1>
                </div>

                {(() => {
                  const liveBooking =
                    bookings.find((b) => b.id === detailBooking.id) ?? detailBooking;
                  return (
                    <div className="space-y-4">
                      <div className="rounded-2xl bg-white dark:bg-[#131C31] border border-slate-200 dark:border-slate-800 p-5 space-y-3 text-sm">
                        <div className="flex justify-between items-center">
                          <div>
                            <p className="text-xs text-slate-500 dark:text-slate-400">
                              Booking Reference
                            </p>
                            <p className="font-mono font-bold text-base text-[#0F2547] dark:text-blue-300 mt-0.5">
                              {liveBooking.bookingReference}
                            </p>
                          </div>
                          <StatusLabel status={liveBooking.status} />
                        </div>

                        <div className="border-t border-slate-100 dark:border-slate-800 pt-3 flex justify-between">
                          <span className="text-slate-500 dark:text-slate-400">Service</span>
                          <span className="font-bold">{liveBooking.serviceNameSnapshot}</span>
                        </div>
                        <div className="flex justify-between">
                          <span className="text-slate-500 dark:text-slate-400">Scheduled Date</span>
                          <span className="font-semibold">
                            {formatReadableDate(liveBooking.bookingDate)}
                          </span>
                        </div>
                        <div className="flex justify-between">
                          <span className="text-slate-500 dark:text-slate-400">Time Slot</span>
                          <span className="font-semibold">
                            {liveBooking.startTimeSnapshot} – {liveBooking.endTimeSnapshot}
                          </span>
                        </div>
                        <div className="flex justify-between">
                          <span className="text-slate-500 dark:text-slate-400">Duration</span>
                          <span className="font-semibold">
                            {formatDuration(liveBooking.durationSnapshot)}
                          </span>
                        </div>
                        <div className="flex justify-between">
                          <span className="text-slate-500 dark:text-slate-400">Total Price</span>
                          <span className="font-extrabold text-base tabular-nums">
                            {formatInr(liveBooking.priceSnapshot)}
                          </span>
                        </div>
                        {liveBooking.notes && (
                          <div className="border-t border-slate-100 dark:border-slate-800 pt-3">
                            <p className="text-xs text-slate-500 dark:text-slate-400">Notes</p>
                            <p className="mt-1 font-medium">{liveBooking.notes}</p>
                          </div>
                        )}
                        {liveBooking.cancelledAt && (
                          <div className="border-t border-slate-100 dark:border-slate-800 pt-3 flex justify-between">
                            <span className="text-slate-500 dark:text-slate-400">Cancelled On</span>
                            <span className="font-semibold">
                              {liveBooking.cancelledAt.split('T')[0]}
                            </span>
                          </div>
                        )}
                      </div>

                      {liveBooking.status === 'Upcoming' && (
                        <button
                          type="button"
                          onClick={() =>
                            setModalAction({ type: 'cancel_booking', booking: liveBooking })
                          }
                          className="w-full min-h-[46px] rounded-xl border border-red-600 text-red-600 dark:text-red-400 dark:border-red-500 text-sm font-semibold hover:bg-red-50 dark:hover:bg-red-950/40 cursor-pointer"
                        >
                          Cancel Booking
                        </button>
                      )}
                    </div>
                  );
                })()}
              </div>
            )}

            {/* PROFILE & SETTINGS SCREEN */}
            {screen === 'profile' && (
              <div className="space-y-5 max-w-2xl mx-auto">
                <div>
                  <h1 className="text-xl sm:text-2xl font-extrabold">Profile & Settings</h1>
                  <p className="text-xs sm:text-sm text-slate-500 dark:text-slate-400 mt-0.5">
                    Personalize appearance, reminders, and local booking preferences
                  </p>
                </div>

                <div className="rounded-2xl bg-white dark:bg-[#131C31] border border-slate-200 dark:border-slate-800 p-5 flex items-center gap-4">
                  <div className="w-14 h-14 rounded-2xl bg-[#0F2547] dark:bg-blue-600 text-white flex items-center justify-center shrink-0">
                    <User className="w-6 h-6" />
                  </div>
                  <div className="min-w-0">
                    <h2 className="text-base font-extrabold">QuickServe Home Account</h2>
                    <p className="text-xs sm:text-sm text-slate-500 dark:text-slate-400 mt-0.5">
                      Offline Local Profile · {bookings.length} saved appointments
                    </p>
                  </div>
                </div>

                <div className="rounded-2xl bg-white dark:bg-[#131C31] border border-slate-200 dark:border-slate-800 divide-y divide-slate-100 dark:divide-slate-800 text-sm">
                  <label className="min-h-[56px] p-4 flex items-center justify-between gap-3 cursor-pointer">
                    <span className="flex items-center gap-3 font-semibold">
                      <Moon className="w-4 h-4 text-slate-500" />
                      <span>
                        <span className="block">Dark Mode</span>
                        <span className="block text-xs font-normal text-slate-500 dark:text-slate-400">
                          Switch between Light and Dark themes
                        </span>
                      </span>
                    </span>
                    <input
                      type="checkbox"
                      checked={appDarkMode}
                      onChange={(e) => toggleDarkMode(e.target.checked)}
                      className="w-4 h-4 accent-blue-600 cursor-pointer"
                    />
                  </label>
                  <label className="min-h-[56px] p-4 flex items-center justify-between gap-3 cursor-pointer">
                    <span className="flex items-center gap-3 font-semibold">
                      <Bell className="w-4 h-4 text-slate-500" />
                      <span>
                        <span className="block">Appointment Reminders</span>
                        <span className="block text-xs font-normal text-slate-500 dark:text-slate-400">
                          Store reminder preference locally on this device
                        </span>
                      </span>
                    </span>
                    <input
                      type="checkbox"
                      checked={remindersEnabled}
                      onChange={(e) => toggleReminders(e.target.checked)}
                      className="w-4 h-4 accent-blue-600 cursor-pointer"
                    />
                  </label>
                </div>

                <div className="rounded-2xl bg-white dark:bg-[#131C31] border border-slate-200 dark:border-slate-800 divide-y divide-slate-100 dark:divide-slate-800 text-sm">
                  <button
                    type="button"
                    onClick={() => setModalAction({ type: 'clear_demo' })}
                    className="w-full min-h-[56px] p-4 flex items-center justify-between text-left hover:bg-slate-50 dark:hover:bg-slate-800/50 cursor-pointer"
                  >
                    <span className="flex items-center gap-3 font-semibold">
                      <Trash2 className="w-4 h-4 text-slate-500" />
                      <span>
                        <span className="block">Clear Sample Bookings</span>
                        <span className="block text-xs font-normal text-slate-500 dark:text-slate-400">
                          Remove preloaded sample records while keeping your bookings
                        </span>
                      </span>
                    </span>
                    <ChevronRight className="w-4 h-4 text-slate-400" />
                  </button>
                  <button
                    type="button"
                    onClick={() => setModalAction({ type: 'reset_demo' })}
                    className="w-full min-h-[56px] p-4 flex items-center justify-between text-left text-red-600 dark:text-red-400 hover:bg-red-50/40 dark:hover:bg-red-950/20 cursor-pointer"
                  >
                    <span className="flex items-center gap-3 font-semibold">
                      <RotateCcw className="w-4 h-4" />
                      <span>
                        <span className="block">Reset App Data</span>
                        <span className="block text-xs font-normal text-slate-500 dark:text-slate-400">
                          Restore original services, time slots, and sample bookings
                        </span>
                      </span>
                    </span>
                    <ChevronRight className="w-4 h-4" />
                  </button>
                </div>

                <div className="rounded-2xl bg-white dark:bg-[#131C31] border border-slate-200 dark:border-slate-800 p-5 space-y-2.5 text-sm">
                  <div className="flex items-center gap-2 font-bold">
                    <Info className="w-4 h-4 text-blue-700 dark:text-blue-400" />
                    <span>About QuickServe</span>
                  </div>
                  <p className="text-xs sm:text-sm text-slate-600 dark:text-slate-300 leading-relaxed">
                    QuickServe — Reliable Services, Right on Time. Version 1.0.0. Built for seamless, offline-first home service scheduling with instant time-slot availability and local persistence.
                  </p>
                  <div className="flex items-center gap-2 pt-1 text-xs font-semibold text-emerald-700 dark:text-emerald-400">
                    <ShieldCheck className="w-4 h-4" />
                    <span>Privacy-first: No sensitive device permissions required</span>
                  </div>
                </div>
              </div>
            )}
          </div>

          {/* Sticky Bottom Action Bars for Wizard Flows */}
          {screen === 'service_details' && selectedService && (
            <div className="sticky bottom-0 z-20 bg-white/95 dark:bg-[#131C31]/95 backdrop-blur border-t border-slate-200 dark:border-slate-800 px-4 sm:px-6 py-3">
              <div className="max-w-2xl mx-auto">
                <button
                  type="button"
                  onClick={() => startBooking(selectedService)}
                  className="w-full min-h-[48px] rounded-xl bg-[#0F2547] dark:bg-blue-600 hover:bg-[#1E3A6E] dark:hover:bg-blue-500 text-white text-sm font-semibold cursor-pointer"
                >
                  Continue to Booking
                </button>
              </div>
            </div>
          )}

          {screen === 'date_selection' && selectedService && (
            <div className="sticky bottom-0 z-20 bg-white/95 dark:bg-[#131C31]/95 backdrop-blur border-t border-slate-200 dark:border-slate-800 px-4 sm:px-6 py-3">
              <div className="max-w-2xl mx-auto">
                <button
                  type="button"
                  onClick={() => {
                    if (!isValidBookingDate(selectedDate)) {
                      setValidationMsg('Past dates cannot be booked.');
                      return;
                    }
                    setSlots(querySlotsForDate(selectedDate));
                    setValidationMsg(null);
                    setScreen('time_slot_selection');
                  }}
                  className="w-full min-h-[48px] rounded-xl bg-[#0F2547] dark:bg-blue-600 hover:bg-[#1E3A6E] dark:hover:bg-blue-500 text-white text-sm font-semibold cursor-pointer"
                >
                  Select Time Slot
                </button>
              </div>
            </div>
          )}

          {screen === 'time_slot_selection' && selectedService && (
            <div className="sticky bottom-0 z-20 bg-white/95 dark:bg-[#131C31]/95 backdrop-blur border-t border-slate-200 dark:border-slate-800 px-4 sm:px-6 py-3">
              <div className="max-w-2xl mx-auto">
                <button
                  type="button"
                  onClick={() => {
                    if (!selectedSlot) {
                      setValidationMsg('Please select an available time slot.');
                      return;
                    }
                    setValidationMsg(null);
                    setScreen('booking_review');
                  }}
                  className="w-full min-h-[48px] rounded-xl bg-[#0F2547] dark:bg-blue-600 hover:bg-[#1E3A6E] dark:hover:bg-blue-500 text-white text-sm font-semibold cursor-pointer"
                >
                  Review Booking
                </button>
              </div>
            </div>
          )}

          {screen === 'booking_review' && selectedService && selectedSlot && (
            <div className="sticky bottom-0 z-20 bg-white/95 dark:bg-[#131C31]/95 backdrop-blur border-t border-slate-200 dark:border-slate-800 px-4 sm:px-6 py-3">
              <div className="max-w-2xl mx-auto space-y-2">
                <button
                  type="button"
                  onClick={handleConfirmBooking}
                  className="w-full min-h-[48px] rounded-xl bg-[#0F2547] dark:bg-blue-600 hover:bg-[#1E3A6E] dark:hover:bg-blue-500 text-white text-sm font-semibold cursor-pointer"
                >
                  Confirm Booking
                </button>
                <div className="grid grid-cols-2 gap-2">
                  <button
                    type="button"
                    onClick={() => setScreen('time_slot_selection')}
                    className="min-h-[42px] rounded-xl border border-slate-300 dark:border-slate-700 text-xs sm:text-sm font-semibold cursor-pointer"
                  >
                    Edit Selection
                  </button>
                  <button
                    type="button"
                    onClick={() => switchMainTab('home')}
                    className="min-h-[42px] rounded-xl border border-red-200 dark:border-red-900 text-xs sm:text-sm font-semibold text-red-600 dark:text-red-400 cursor-pointer"
                  >
                    Cancel
                  </button>
                </div>
              </div>
            </div>
          )}

          {/* Fixed Bottom Navigation Bar */}
          {showBottomNav && (
            <nav
              aria-label="Primary app navigation"
              className="fixed bottom-0 left-0 right-0 z-30 bg-white/95 dark:bg-[#131C31]/95 backdrop-blur border-t border-slate-200 dark:border-slate-800"
            >
              <div className="max-w-4xl mx-auto grid grid-cols-4 h-16">
                {(
                  [
                    { id: 'home', label: 'Home', icon: Home },
                    { id: 'all_services', label: 'Services', icon: Grid2x2 },
                    { id: 'my_bookings', label: 'My Bookings', icon: Calendar },
                    { id: 'profile', label: 'Profile', icon: User },
                  ] as const
                ).map((item) => {
                  const Icon = item.icon;
                  const active = activeTab === item.id;
                  return (
                    <button
                      key={item.id}
                      type="button"
                      onClick={() => switchMainTab(item.id)}
                      className={`flex flex-col items-center justify-center gap-1 min-h-[44px] transition-colors cursor-pointer ${
                        active
                          ? 'text-[#0F2547] dark:text-blue-400 font-bold'
                          : 'text-slate-500 dark:text-slate-400 hover:text-slate-900 dark:hover:text-slate-200 font-medium'
                      }`}
                    >
                      <Icon className="w-5 h-5" />
                      <span className="text-[11px] leading-none whitespace-nowrap">
                        {item.label}
                      </span>
                    </button>
                  );
                })}
              </div>
            </nav>
          )}
        </div>

        {/* Accessible In-App Confirmation Dialog */}
        {modalAction && (
          <div className="fixed inset-0 bg-black/50 backdrop-blur-xs flex items-center justify-center p-4 z-50">
            <div className="w-full max-w-sm rounded-2xl bg-white dark:bg-[#131C31] border border-slate-200 dark:border-slate-700 p-5 shadow-xl space-y-3">
              <h4 className="text-base font-bold">
                {modalAction.type === 'cancel_booking'
                  ? 'Cancel Booking?'
                  : modalAction.type === 'clear_demo'
                    ? 'Clear Sample Bookings?'
                    : 'Reset App Data?'}
              </h4>
              <p className="text-xs sm:text-sm text-slate-600 dark:text-slate-300 leading-relaxed">
                {modalAction.type === 'cancel_booking'
                  ? `Cancel ${modalAction.booking.serviceNameSnapshot} (${modalAction.booking.bookingReference})? Slot availability will be restored immediately.`
                  : modalAction.type === 'clear_demo'
                    ? 'Removes preloaded sample bookings while preserving all bookings you created.'
                    : 'Clears all bookings and restores the original 7 services, 7 time slots, and 6 sample bookings.'}
              </p>
              <div className="flex justify-end gap-2 pt-2">
                <button
                  type="button"
                  onClick={() => setModalAction(null)}
                  className="min-h-[40px] px-4 py-2 rounded-xl text-xs font-semibold text-slate-600 dark:text-slate-300 hover:bg-slate-100 dark:hover:bg-slate-800 cursor-pointer"
                >
                  Keep
                </button>
                <button
                  type="button"
                  onClick={() => {
                    if (modalAction.type === 'cancel_booking') {
                      handleConfirmCancelBooking(modalAction.booking);
                    } else if (modalAction.type === 'clear_demo') {
                      const count = clearDemoBookingsStore();
                      refreshFromDb();
                      setModalAction(null);
                      showToast(`Removed ${count} sample booking(s).`);
                    } else {
                      resetDemoEnvironmentStore();
                      refreshFromDb();
                      setModalAction(null);
                      showToast('App data reset to initial seeded state.');
                    }
                  }}
                  className="min-h-[40px] px-4 py-2 rounded-xl bg-red-600 hover:bg-red-700 text-white text-xs font-semibold cursor-pointer"
                >
                  Confirm
                </button>
              </div>
            </div>
          </div>
        )}

        {/* Toast Feedback */}
        {toastMessage && (
          <div className="fixed bottom-20 left-1/2 -translate-x-1/2 w-[calc(100%-2rem)] max-w-md rounded-xl bg-slate-900 dark:bg-slate-100 text-white dark:text-slate-900 px-4 py-2.5 text-xs sm:text-sm font-semibold shadow-lg z-40 text-center">
            {toastMessage}
          </div>
        )}
      </div>
    </div>
  );
};
