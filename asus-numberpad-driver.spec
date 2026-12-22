Name:           asus-numberpad-driver
Version:        7.4.0
Release:        1%{?dist}
Summary:        Driver for NumberPad on touchpads of Asus laptops

License:        GPL-2.0-only
URL:            https://github.com/asus-linux-drivers/asus-numberpad-driver
Source0:        %{url}/archive/v%{version}/%{name}-%{version}.tar.gz
Source1:        70-asus-numberpad-driver.rules
Source2:        asus-numberpad-driver.service
# Upstream pull requests 326, 327, 328 and NumLock state without access to the
# keyboard. Remove when they are released.

BuildArch:      noarch

BuildRequires:  python3-devel
BuildRequires:  systemd-rpm-macros
# tests
BuildRequires:  python3dist(libevdev)
BuildRequires:  python3dist(numpy)

Requires:       python3dist(pygobject)
Requires:       python3dist(libevdev)
Requires:       python3dist(numpy)
Requires:       python3dist(pyasyncore)
Requires:       python3dist(pyinotify)
Requires:       python3dist(pywayland)
Requires:       python3dist(systemd-python)
Requires:       python3dist(xcffib)
Requires:       python3dist(xkbcommon)
Requires:       python3dist(python-xlib)
Requires:       systemd-udev
# detection of the keyboard layout
Recommends:     python3-dbus

%description
User space driver for the NumberPad, a numeric keypad built into touchpads of
some Asus laptops. It turns the NumberPad and its backlight on and off and
sends the keys. The layout of the NumberPad is detected automatically.

%prep
%autosetup -p1

%build

%install
install -Dpm 0755 numberpad.py %{buildroot}%{_datadir}/%{name}/numberpad.py
install -pm 0644 layout_detection.py laptop_numberpad_layouts laptop_touchpad_numberpad_layouts.csv \
    -t %{buildroot}%{_datadir}/%{name}
install -Dpm 0644 layouts/*.py -t %{buildroot}%{_datadir}/%{name}/layouts
%py_byte_compile %{python3} %{buildroot}%{_datadir}/%{name}

install -Dpm 0644 %{SOURCE1} -t %{buildroot}%{_udevrulesdir}
install -Dpm 0644 %{SOURCE2} -t %{buildroot}%{_userunitdir}

%check
# test_brightness.py is not run, it needs the real touchpad
for test in tests/test_*.py; do
    [ "$test" = tests/test_brightness.py ] && continue
    %{python3} -m unittest discover -s tests -p "${test#tests/}"
done

%post
%systemd_user_post asus-numberpad-driver.service

%posttrans
# apply the rules to already connected devices
udevadm control --reload >/dev/null 2>&1 || :
udevadm trigger --subsystem-match=input --subsystem-match=hidraw --subsystem-match=misc >/dev/null 2>&1 || :

%preun
%systemd_user_preun asus-numberpad-driver.service

%postun
%systemd_user_postun_with_restart asus-numberpad-driver.service

%files
%license LICENSE.md
%doc README.md CHANGELOG.md
%{_datadir}/%{name}/
%{_udevrulesdir}/70-asus-numberpad-driver.rules
%{_userunitdir}/asus-numberpad-driver.service

%changelog
* Tue Dec 22 2026 Martin Szathmari <11727242+martinszathmari@users.noreply.github.com> - 7.4.0-1
- Update to 7.4.0, which includes all changes of fedora-packaging.patch

* Thu Dec 17 2026 Martin Szathmari <11727242+martinszathmari@users.noreply.github.com> - 7.3.1-1
- Initial package
