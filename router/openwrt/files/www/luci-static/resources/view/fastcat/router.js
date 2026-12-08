'use strict';
'require view';
'require rpc';
'require poll';

const status = rpc.declare({ object: 'fastcat-router', method: 'status' });
const start = rpc.declare({ object: 'fastcat-router', method: 'start' });
const stop = rpc.declare({ object: 'fastcat-router', method: 'stop' });
const sync = rpc.declare({ object: 'fastcat-router', method: 'sync' });

function routerCall(method, params) {
	return rpc.declare({ object: 'fastcat-router', method, params: params || [] });
}

const nodes = routerCall('nodes');
const devices = routerCall('devices');
const platform = routerCall('platform');
const selectNode = routerCall('select', ['group', 'node']);
const testNode = routerCall('delay', ['group', 'node']);
const saveDevice = routerCall('device', ['ip', 'policy']);
const login = routerCall('login', ['email', 'password']);
const saveSettings = routerCall('settings', ['mode']);
const saveAutoStart = routerCall('autostart', ['enabled']);
const saveAutoConnect = routerCall('autoconnect', ['enabled']);
const startBackground = routerCall('background');

const zh = {
	'Home': '首页', 'Tools & settings': '工具设置', 'Back to home': '返回首页',
	'Connected': '已连接', 'Disconnected': '未连接', 'Connect': '点击连接',
	'Disconnect': '断开连接', 'Connecting…': '正在连接…', 'Disconnecting…': '正在断开…',
	'Current version': '当前版本', 'Mode change failed.': '代理模式切换失败。',
	'LAN proxy': '局域网代理', 'Subscription': '套餐用量', 'Account': '账号',
	'Checking status': '正在读取状态',
	'Status unavailable': '暂时无法读取状态', 'Start proxy': '启动代理',
	'Stop proxy': '停止代理', 'Sync subscription': '同步订阅', 'Working…': '处理中…',
	'Start requested. Waiting for the proxy.': '已请求启动，正在等待代理生效。',
	'Subscription sync requested.': '已请求同步订阅。',
	'The operation failed. Check the system log.': '操作失败，请查看系统日志。',
	'Session saved': '已登录', 'Setup required': '未登录', 'Sign in again': '重新登录',
	'Account authorization expired. Sign in again to start the proxy.': '设备授权已失效，重新登录后即可启动代理。',
	'Network status': '网络状态', 'Platform online': '平台连接正常', 'Platform unavailable': '无法连接平台',
	'Checking platform': '正在检查平台', 'Node controls are starting.': '正在连接代理内核…', 'WAN route available': 'WAN 有路由', 'No WAN route': 'WAN 无路由',
	'Update subscription': '更新订阅', 'Test all nodes': '批量测速', 'Testing latency': '测速中…',
	'Close': '关闭', 'Not tested': '未测速',
	'Expired on {date}': '已于 {date} 到期',
	'Expires on {date}, {days} days remaining': '于 {date} 到期，距离到期还有 {days} 天',
	'Used traffic will reset in {days} days': '已用流量将在 {days} 天后重置',
	'Used traffic has been reset today': '已用流量已在今天重置',
	'No data limit': '不限流量', 'Unknown protocol': '未知协议',
	'Choose node': '节点选择', 'Node': '节点', 'Current node': '当前节点',
	'Start the proxy to choose a node.': '启动代理后即可选择节点。',
	'No selectable nodes': '暂无可选节点', 'Use node': '切换节点', 'Test latency': '测试延迟',
	'Node selected': '已切换节点', 'Latency unavailable': '无法测得延迟', 'Failed': '失败',
	'Device routing': '设备分流', 'LAN devices': '局域网设备', 'Enter an IP manually': '手动输入 IP',
	'Device IP': '设备 IP', 'Routing policy': '分流策略', 'Smart routing': '智能分流',
	'Use FastCat proxy': '全局代理', 'Direct': '直接连接', 'Apply policy': '应用策略',
	'Device policy saved': '设备策略已保存',
	'Policies follow the IP address. Reserve a DHCP address for each device. Enter IPv6 addresses separately.': '策略按 IP 地址匹配。建议为设备设置 DHCP 静态地址，IPv6 地址需单独添加。',
	'Sign in': '登录',
	'Email': '邮箱', 'Password': '密码',
	'Could not load verified platform configuration. Try again.': '无法加载已验证的平台配置，请重试。',
	'Open LuCI over HTTPS to sign in.': '请通过 HTTPS 打开路由器管理页后登录。',
	'Open HTTPS sign-in': '打开 HTTPS 登录页',
	'Stop the proxy before signing in again.': '请先停止代理，再重新登录。',
	'Signing in and fetching your subscription…': '正在登录并拉取订阅…',
	'Account and subscription saved.': '账号和订阅已保存。',
	'Install the Router subscription keys before signing in.': '请先在路由器配置订阅解密密钥。',
	'Sign-in failed. Check your account and subscription.': '登录未完成，请检查账号和订阅。',
	'No subscription data yet': '暂无套餐数据',
	'Used': '已用', 'Total': '总计',
	'Last synced': '最近同步', 'Once a session is saved, you can refresh the subscription here.': '登录后可在此刷新订阅。',
	'Settings': '设置', 'Language': '语言', 'Follow system': '跟随系统', 'Routing mode': '代理模式', 'Rule mode': '智能分流', 'Global mode': '全局代理',
	'Theme': '主题', 'Light': '浅色', 'Dark': '深色', 'Automatic': '自动', 'Start at boot': '开机自启',
	'Auto-connect': '自动连接', 'Start background service': '启动后台服务',
	'Background service started.': '后台服务已启动。',
	'Start the background service when the router boots.': '路由器开机时启动快猫后台。',
	'Connect the proxy when the background service starts.': '快猫后台启动时连接代理。',
	'Settings saved': '设置已保存', 'Settings failed': '设置保存失败'
};

const themeKey = 'fastcat.router.theme';
const themeChoices = [['light', 'Light'], ['dark', 'Dark'], ['auto', 'Automatic']];

function readTheme() {
	try {
		const stored = localStorage.getItem(themeKey);
		if (themeChoices.some(([value]) => value === stored)) return stored;
	} catch (_) { /* Storage may be disabled in this browser. */ }
	return 'auto';
}

const languageKey = 'fastcat.router.language';
const languageChoices = ['system', 'zh-CN', 'en'];

function readLanguage() {
	const fromURL = new URLSearchParams(location.search).get('fastcat-language');
	if (languageChoices.includes(fromURL)) return fromURL;
	try {
		const stored = localStorage.getItem(languageKey);
		if (languageChoices.includes(stored)) return stored;
	} catch (_) { /* Storage may be disabled in this browser. */ }
	return 'system';
}

const languagePreference = readLanguage();
const systemLanguage = navigator.language || document.documentElement.lang || 'en';
const locale = languagePreference === 'system'
	? (/^zh(?:[-_]|$)/i.test(systemLanguage) ? 'zh-CN' : 'en')
	: languagePreference;

function label(text, values = {}) {
	const translated = locale === 'zh-CN' ? (zh[text] || text) : text;
	return translated.replace(/\{(\w+)\}/g, (placeholder, key) => values[key] ?? placeholder);
}

function changeLanguage(preference) {
	if (!languageChoices.includes(preference) || preference === languagePreference) return;
	const url = new URL(location.href);
	try {
		localStorage.setItem(languageKey, preference);
		url.searchParams.delete('fastcat-language');
	} catch (_) {
		url.searchParams.set('fastcat-language', preference);
	}
	location.replace(url.href);
}

function element(tag, type, text) {
	return E(tag, { 'class': type }, text);
}

function formatBytes(bytes) {
	const units = ['B', 'KB', 'MB', 'GB'];
	let unit = 0;
	while (bytes >= 1024 && unit < units.length - 1) {
		bytes /= 1024;
		unit++;
	}
	const digits = bytes >= 1000 ? 0 : bytes >= 100 ? 1 : 2;
	return new Intl.NumberFormat(locale, { useGrouping: false, maximumFractionDigits: digits }).format(bytes) + ' ' + units[unit];
}

function dateValue(seconds, includeTime) {
	const value = new Date(Number(seconds) * 1000);
	return Number(seconds) > 0 && Number.isFinite(value.getTime())
		? (includeTime ? value.toLocaleString(locale) : value.toLocaleDateString(locale))
		: '—';
}

function calendarDays(from, to) {
	const localDay = date => Date.UTC(date.getFullYear(), date.getMonth(), date.getDate());
	return (localDay(to) - localDay(from)) / 86400000;
}

function planExpiryDate(date) {
	const pad = value => String(value).padStart(2, '0');
	return [date.getFullYear(), pad(date.getMonth() + 1), pad(date.getDate())].join('/') +
		' ' + [pad(date.getHours()), pad(date.getMinutes())].join(':');
}

function planView(raw) {
	let plan;
	try { plan = JSON.parse(raw || '{}') || {}; } catch (_) { plan = {}; }
	const complete = [plan.transfer_enable, plan.u, plan.d].every(value =>
		typeof value === 'number' && Number.isFinite(value) && value >= 0);
	if (!complete)
		return [element('p', 'fc-empty', label('No subscription data yet'))];
	const limit = plan.transfer_enable;
	const used = plan.u + plan.d;
	const percent = limit > 0 ? used / limit : 0;
	const now = new Date();
	const expiry = new Date(Number(plan.expired_at) * 1000);
	const hasExpiry = expiry.getTime() > 0;
	const expired = hasExpiry && expiry <= now;
	const remainingDays = hasExpiry ? Math.max(0, calendarDays(now, expiry)) : 0;
	const reset = new Date(Number(plan.next_reset_at) * 1000);
	const rawResetDays = plan.reset_day;
	const reportedDays = typeof rawResetDays === 'number' ? Math.trunc(rawResetDays)
		: typeof rawResetDays === 'string' && /^-?\d+$/.test(rawResetDays.trim()) ? Number(rawResetDays) : NaN;
	const resetDays = reportedDays >= 0 ? reportedDays : reset > now ? calendarDays(now, reset) : null;
	const showReset = hasExpiry && !expired && resetDays !== null && resetDays < remainingDays;
	const expiryText = hasExpiry ? label(expired ? 'Expired on {date}' : 'Expires on {date}, {days} days remaining',
		{ date: planExpiryDate(expiry), days: remainingDays }) : '';
	const heading = plan.plan?.name || label('Subscription');
	return [
		element('h3', 'fc-plan-name', heading),
		expiryText ? element('p', 'fc-plan-expiry' + (expired ? ' fc-error' : remainingDays < 7 ? ' fc-warn' : ''), expiryText) : '',
		showReset ? element('p', 'fc-plan-expiry', label(resetDays === 0
			? 'Used traffic has been reset today' : 'Used traffic will reset in {days} days', { days: resetDays })) : '',
		limit > 0 ? E('div', { 'class': 'fc-plan-meter' + (percent >= 1 ? ' fc-error' : percent >= .9 ? ' fc-warn' : '') }, [
			E('progress', { 'class': 'fc-progress', value: Math.min(used, limit), max: limit, 'aria-label': label('Used') }),
			E('strong', {}, new Intl.NumberFormat(locale, { style: 'percent', maximumFractionDigits: percent >= 1 ? 0 : 1 }).format(percent))
		]) : '',
		element('p', 'fc-plan-traffic', label('Used') + ' ' + formatBytes(used) + ' / ' +
			(limit > 0 ? label('Total') + ' ' + formatBytes(limit) : label('No data limit')))
	].filter(Boolean);
}

return view.extend({
	load: function() { return status().catch(() => null); },

	render: function(initial) {
		let state = initial;
		let pending = '';
		let expected = null;
		let deadline = 0;
		let requestInFlight = false;
		let currentPage = 'home';
		let modeChanging = false;
		let settingsChanging = false;

		const connectionStatus = E('p', { 'class': 'fc-connection-status', role: 'status' });
		const blockedHelp = element('p', 'fc-description', label('Account authorization expired. Sign in again to start the proxy.'));
		const quota = element('div', 'fc-quota-content');
		const account = element('strong', 'fc-account-state');
		const updated = element('span', 'fc-value');
		const network = E('span', { 'class': 'fc-state fc-network', 'aria-label': label('Network status') });
		const nodeStatus = E('p', { 'class': 'fc-feedback', role: 'status' });
		const deviceStatus = E('p', { 'class': 'fc-feedback', role: 'status' });
		const loginStatus = E('p', { 'class': 'fc-feedback', role: 'status' });
		const nodeGrid = E('div', { 'class': 'fc-node-grid' });
		const nodeUpdate = button('Update subscription', 'fc-secondary');
		const batchTest = button('Test all nodes', 'fc-secondary');
		const closeNodes = button('Close', 'fc-secondary');
		const nodeAvailability = element('p', 'fc-description');
		const homeNodeValue = element('strong', 'fc-shortcut-value');
		const nodeForm = E('div', { 'class': 'fc-node-list', id: 'fc-node-list' }, [nodeAvailability, nodeGrid]);
		let nodeGroup = null;
		let protocols = {};
		let displayNumber = false;
		let nodeDialogGeneration = 0;
		let selectingNode = false;
		let batchRunning = false;
		let nodeEpoch = 0;
		const measurements = new Map();
		const testingNodes = new Set();
		const latencyButtons = new Map();
		let nodesLoading = false;
		let nextNodesCheck = 0;
		let nextPlatformCheck = 0;
		let platformAvailable = null;
		const languagePicker = E('select', { 'class': 'fc-input' }, [
			E('option', { value: 'system' }, label('Follow system')),
			E('option', { value: 'zh-CN', lang: 'zh-CN' }, '简体中文'),
			E('option', { value: 'en', lang: 'en' }, 'English')
		]);
		languagePicker.value = languagePreference;
		languagePicker.addEventListener('change', () => changeLanguage(languagePicker.value));

		const systemTheme = matchMedia('(prefers-color-scheme: dark)');
		const themePicker = E('select', { 'class': 'fc-input' }, themeChoices.map(([value, text]) =>
			E('option', { value }, label(text))));
		themePicker.value = readTheme();
		themePicker.addEventListener('change', () => {
			try { localStorage.setItem(themeKey, themePicker.value); } catch (_) { /* Apply for this page. */ }
			applyTheme();
		});
		systemTheme.addEventListener('change', applyTheme);

		const modeChoices = [['rule', 'Rule mode'], ['global', 'Global mode']];
		const modeButtons = modeChoices.map(([value, text]) => {
			const control = E('button', { 'class': 'fc-mode-option', type: 'button' }, label(text));
			control.addEventListener('click', () => changeMode(value));
			return control;
		});
		const autoStart = E('input', { type: 'checkbox', role: 'switch' });
		const autoConnect = E('input', { type: 'checkbox', role: 'switch' });
		const backgroundButton = button('Start background service', 'fc-secondary');
		const settingsStatus = E('p', { 'class': 'fc-feedback', role: 'status', hidden: true });

		const devicePicker = E('select', { 'class': 'fc-input' });
		const deviceIP = input('text', { required: '', placeholder: '192.168.1.123' });
		const devicePolicy = E('select', { 'class': 'fc-input' },
			[['smart', 'Smart routing'], ['proxy', 'Use FastCat proxy'], ['direct', 'Direct']]
				.map(([value, text]) => E('option', { value }, label(text))));
		const applyPolicy = button('Apply policy', 'fc-primary', 'submit');
		const deviceForm = E('form', { 'class': 'fc-form' }, [
			field('LAN devices', devicePicker), field('Device IP', deviceIP), field('Routing policy', devicePolicy),
			E('div', { 'class': 'fc-actions' }, [applyPolicy]), deviceStatus
		]);
		let policies = {};
		let loadedDevices = false;

		const email = input('email', { required: '', autocomplete: 'username' });
		const password = input('password', { required: '', autocomplete: 'current-password', maxlength: 4096 });
		const submit = button('Sign in', 'fc-primary', 'submit');
		const loginHelp = element('p', 'fc-description');
		const loginForm = E('form', { 'class': 'fc-form' }, [
			field('Email', email), field('Password', password),
			E('div', { 'class': 'fc-actions' }, [submit])
		]);
		const secureLogin = location.protocol === 'https:';
		const httpsPage = new URL(location.pathname, location.origin);
		httpsPage.protocol = 'https:';
		if (languagePreference !== 'system') httpsPage.searchParams.set('fastcat-language', languagePreference);
		const signIn = E('details', { 'class': 'fc-login' }, [
			E('summary', {}, label('Sign in')), loginHelp,
			secureLogin ? '' : E('a', { href: httpsPage.href }, label('Open HTTPS sign-in')),
			loginForm, loginStatus
		]);
		let waitingLogin = false;
		const message = E('p', { 'class': 'fc-feedback', role: 'status' });
		const powerLabel = element('span', 'fc-power-label');
		const proxyButton = E('button', { 'class': 'fc-power-button', type: 'button' }, [
			E('span', { 'class': 'fc-power-face' }, [
				E('span', { 'class': 'fc-power-icon', 'aria-hidden': 'true' }), powerLabel
			])
		]);
		const homeAccountValue = element('strong', 'fc-shortcut-value');
		const versionLine = element('p', 'fc-version-line');

		function feedback(text, error) {
			message.textContent = label(text);
			message.classList.toggle('fc-error', !!error);
		}

		function display() {
			const running = state && state.running === true;
			const blocked = state && state.blocked === true;
			const configured = state && state.configured === true;
			const statusText = label(!state ? 'Status unavailable' : pending === 'proxy'
				? (expected ?? !running) ? 'Connecting…' : 'Disconnecting…'
				: running ? 'Connected' : 'Disconnected');
			if (connectionStatus.textContent !== statusText) connectionStatus.textContent = statusText;
			connectionStatus.classList.toggle('fc-online', running && pending !== 'proxy');
			blockedHelp.hidden = !blocked || running;
			const powerAction = label(running ? 'Disconnect' : 'Connect');
			const startedAt = Number(state?.startedAt || 0);
			const elapsed = startedAt > 0 ? Math.max(0, Math.floor(Date.now() / 1000) - startedAt) : 0;
			const clock = [Math.floor(elapsed / 3600), Math.floor(elapsed / 60) % 60, elapsed % 60]
				.map(part => String(part).padStart(2, '0')).join(':');
			powerLabel.textContent = pending === 'proxy'
				? label((expected ?? !running) ? 'Connecting…' : 'Disconnecting…')
				: running && startedAt > 0 ? clock : powerAction;
			proxyButton.classList.toggle('fc-power-active', !!running);
			proxyButton.setAttribute('aria-label', powerAction);
			proxyButton.setAttribute('aria-pressed', String(!!running));
			proxyButton.disabled = !state || !!pending || ((blocked || state.ready === false) && !running);
			account.textContent = label(!state ? 'Status unavailable' : blocked ? 'Sign in again' : configured ? 'Session saved' : 'Setup required');
			homeAccountValue.textContent = account.textContent;
			updated.textContent = dateValue(state && state.planUpdated, true);
			const networkText = !state ? 'Status unavailable' : !state.wan ? 'No WAN route'
				: !configured ? 'WAN route available' : platformAvailable === null ? 'Checking platform'
				: platformAvailable ? 'Platform online' : 'Platform unavailable';
			versionLine.textContent = state?.version ? label('Current version') + ' · v' + state.version : '';
			network.textContent = label(networkText);
			network.classList.toggle('fc-online', networkText === 'Platform online' || networkText === 'WAN route available');
			network.classList.toggle('fc-network-warning', networkText === 'Platform unavailable' || networkText === 'No WAN route');
			signIn.querySelector('summary').textContent = label(configured ? 'Sign in again' : 'Sign in');
			const showLogin = secureLogin && state && !running;
			loginForm.hidden = !showLogin;
			loginHelp.textContent = !secureLogin ? label('Open LuCI over HTTPS to sign in.')
				: running ? label('Stop the proxy before signing in again.') : '';
			submit.textContent = label(configured ? 'Sign in again' : 'Sign in');
			submit.disabled = !showLogin || waitingLogin || state.loginState === 'pending';
			signIn.open = signIn.open || !!(state && (!configured || blocked));
			renderLoginState(state && state.loginState);
			nodeUpdate.disabled = !configured || blocked || !!pending;
			batchTest.disabled = !running || !nodeGroup || batchRunning;
			batchTest.textContent = label(batchRunning ? 'Testing latency' : 'Test all nodes');
			if (!running) {
				if (nodeGroup) {
					nodeGroup = null;
					clearMeasurements();
					renderNodes();
				}
				nextNodesCheck = 0;
			}
			nodeAvailability.hidden = !!nodeGroup?.all?.length;
			nodeAvailability.textContent = label(!running ? 'Start the proxy to choose a node.'
				: nodeGroup ? 'No selectable nodes' : 'Node controls are starting.');
			homeNodeValue.textContent = nodeGroup?.now || label(running ? 'No selectable nodes' : 'Choose node');
			modeButtons.forEach((control, index) => {
				const active = modeChoices[index][0] === (state?.routingMode || 'rule');
				control.disabled = !state?.ready || blocked || !!pending || modeChanging;
				control.setAttribute('aria-pressed', String(active));
			});
			deviceForm.hidden = !(state && state.ready);
			applyPolicy.disabled = !loadedDevices;
			autoStart.disabled = autoConnect.disabled = !state || settingsChanging;
			backgroundButton.disabled = !state || settingsChanging;
			backgroundButton.hidden = state?.backgroundRunning === true;
			if (!settingsChanging && state) {
				autoStart.checked = !!state.autoStart;
				autoConnect.checked = !!state.autoConnect;
			}

			quota.replaceChildren(...planView(state && state.plan));
		}

		function button(text, variant, type = 'button') {
			return E('button', { 'class': 'fc-button ' + variant, type }, label(text));
		}

		function input(type, attributes) {
			return E('input', { 'class': 'fc-input', type, ...attributes });
		}

		function field(text, control) {
			return E('label', { 'class': 'fc-field' }, [element('span', 'fc-label', label(text)), control]);
		}

		function notice(target, text, error) {
			target.textContent = text ? label(text) : '';
			target.classList.toggle('fc-error', !!error);
		}

		function renderLoginState(value) {
			const texts = {
				pending: 'Signing in and fetching your subscription…',
				ok: 'Account and subscription saved.',
				keys: 'Install the Router subscription keys before signing in.',
				config: 'Could not load verified platform configuration. Try again.',
				failed: 'Sign-in failed. Check your account and subscription.'
			};
			if (waitingLogin) value = 'pending';
			notice(loginStatus, texts[value] || '', value === 'keys' || value === 'config' || value === 'failed');
		}

		function clearMeasurements() {
			nodeEpoch++;
			measurements.clear();
			testingNodes.clear();
			batchRunning = false;
		}

		function updateLatency(name) {
			const tile = latencyButtons.get(name);
			if (!tile) return;
			const testing = testingNodes.has(name);
			const result = measurements.get(name);
			const raw = result?.raw;
			const caption = testing ? label('Testing latency') : !result ? label('Not tested')
				: raw > 0 ? result.display + ' ms' : label('Latency unavailable');
			tile.disabled = testing;
			tile.setAttribute('aria-label', label('Test latency') + ' · ' + name + ' · ' + caption);
			tile.title = caption;
			tile.className = 'fc-node-latency' + (result ? raw <= 0 ? ' fc-error' : raw >= 500 ? ' fc-warn' : ' fc-good' : '');
			const visual = testing ? E('span', { 'class': 'fc-latency-spinner', 'aria-hidden': 'true' })
				: !result ? E('span', { 'aria-hidden': 'true' }, '⚡︎')
				: displayNumber ? element('span', 'fc-latency-pill', raw > 0 ? caption : label('Failed'))
				: raw <= 0 ? E('span', { 'aria-hidden': 'true' }, '×')
				: E('span', { 'class': 'fc-latency-bars' + (raw >= 500 ? ' fc-slow' : ''), 'aria-hidden': 'true' },
					[1, 2, 3].map(() => E('i')));
			tile.replaceChildren(visual);
		}

		function renderNodes() {
			const group = nodeGroup;
			latencyButtons.clear();
			nodeGrid.replaceChildren(...(group?.all || []).map(name => {
				const selected = name === group.now;
				const choose = E('button', { type: 'button', 'class': 'fc-node-select', 'aria-pressed': String(selected) }, [
					E('span', { 'class': 'fc-node-radio', 'aria-hidden': 'true' }, selected ? '✓' : ''),
					E('span', { 'class': 'fc-node-card-body' }, [
						E('strong', { title: name }, name),
						E('span', { 'class': 'fc-node-card-meta' }, [
							element('span', 'fc-node-tag', protocols[name] || label('Unknown protocol')),
							selected ? element('span', 'fc-node-tag fc-current-tag', label('Current node')) : ''
						])
					])
				]);
				choose.addEventListener('click', () => chooseNode(name));
				const latency = E('button', { type: 'button', 'class': 'fc-node-latency' });
				latencyButtons.set(name, latency);
				latency.addEventListener('click', () => measureNode(name));
				updateLatency(name);
				return E('div', { 'class': 'fc-node-card' + (selected ? ' fc-selected' : '') }, [choose, latency]);
			}));
		}

		async function loadNodes() {
			if (nodesLoading) return;
			nodesLoading = true;
			nextNodesCheck = Date.now() + 15000;
			try {
				const payload = await nodes();
				if (!state?.running) return;
				const groups = Array.isArray(payload?.groups) ? payload.groups : [];
				const next = groups.find(group => group.name === '快猫') || groups[0] || null;
				const listChanged = nodeGroup?.name !== next?.name ||
					JSON.stringify(nodeGroup?.all) !== JSON.stringify(next?.all);
				const render = listChanged || nodeGroup?.now !== next?.now ||
					displayNumber !== (payload?.displayNumber === true) ||
					JSON.stringify(protocols) !== JSON.stringify(payload?.protocols || {});
				if (listChanged) clearMeasurements();
				nodeGroup = next;
				protocols = payload?.protocols || {};
				displayNumber = payload?.displayNumber === true;
				if (render || !nodeGrid.childElementCount) renderNodes();
				display();
			} catch (_) {
				notice(nodeStatus, 'The operation failed. Check the system log.', true);
			} finally { nodesLoading = false; }
		}

		async function loadDevices() {
			try {
				const data = await devices();
				if (!data?.policies) return;
				const selected = devicePicker.value;
				policies = data.policies;
				const leases = data.leases || {};
				const ips = [...new Set([...Object.keys(leases), ...Object.keys(policies)])].sort();
				devicePicker.replaceChildren(E('option', { value: '' }, label('Enter an IP manually')),
					...ips.map(ip => E('option', { value: ip }, leases[ip] ? leases[ip] + ' · ' + ip : ip)));
				if (ips.includes(selected)) devicePicker.value = selected;
				loadedDevices = true;
				applyPolicy.disabled = false;
			} catch (_) {
				notice(deviceStatus, 'The operation failed. Check the system log.', true);
			}
		}

		async function chooseNode(name) {
			const group = nodeGroup;
			if (!state?.running || selectingNode || !group?.all.includes(name)) return;
			if (group.now === name) {
				closeNodeDialog();
				return;
			}
			const dialogGeneration = nodeDialogGeneration;
			selectingNode = true;
			try {
				if (!(await selectNode(group.name, name))?.ok) throw new Error();
				if (nodeGroup?.name !== group.name) return;
				nodeGroup.now = name;
				renderNodes();
				display();
				if (nodeDialog.open && nodeDialogGeneration === dialogGeneration) closeNodeDialog();
			} catch (_) { notice(nodeStatus, 'The operation failed. Check the system log.', true); }
			finally { selectingNode = false; }
		}

		async function measureNode(name) {
			const group = nodeGroup;
			if (!state?.running || !group?.all.includes(name) || testingNodes.has(name)) return;
			const epoch = nodeEpoch;
			testingNodes.add(name);
			updateLatency(name);
			try {
				const result = await testNode(group.name, name);
				const raw = Number(result?.delay);
				const value = Number(result?.displayDelay ?? result?.delay);
				if (epoch === nodeEpoch) measurements.set(name, {
					raw: Number.isFinite(raw) && raw > 0 ? raw : -1,
					display: Number.isFinite(value) && value > 0 ? value : raw
				});
			} catch (_) {
				if (epoch === nodeEpoch) measurements.set(name, { raw: -1 });
			} finally {
				if (epoch === nodeEpoch) {
					testingNodes.delete(name);
					updateLatency(name);
				}
			}
		}

		nodeUpdate.addEventListener('click', () => action('sync'));
		batchTest.addEventListener('click', async () => {
			if (batchRunning || !state?.running || !nodeGroup) return;
			const epoch = nodeEpoch;
			const names = nodeGroup.all.filter(name => !testingNodes.has(name));
			batchRunning = true;
			display();
			let cursor = 0;
			try {
				await Promise.all(Array.from({ length: Math.min(4, names.length) }, async () => {
					while (cursor < names.length && epoch === nodeEpoch && state?.running)
						await measureNode(names[cursor++]);
				}));
			} finally {
				if (epoch === nodeEpoch) { batchRunning = false; display(); }
			}
		});
		devicePicker.addEventListener('change', () => {
			deviceIP.value = devicePicker.value;
			devicePolicy.value = policies[deviceIP.value] || 'smart';
		});
		deviceIP.addEventListener('change', () => { devicePolicy.value = policies[deviceIP.value.trim()] || 'smart'; });
		deviceForm.addEventListener('submit', async event => {
			event.preventDefault();
			applyPolicy.disabled = true;
			try {
				if (!(await saveDevice(deviceIP.value.trim(), devicePolicy.value))?.ok) throw new Error();
				notice(deviceStatus, 'Device policy saved');
				await loadDevices();
			} catch (_) { notice(deviceStatus, 'The operation failed. Check the system log.', true); }
			finally { applyPolicy.disabled = false; }
		});
		async function changeMode(mode) {
			if (modeChanging || !state?.ready || state.blocked || pending || state.routingMode === mode) return;
			modeChanging = true;
			requestInFlight = true;
			display();
			try {
				if (!(await saveSettings(mode))?.ok) throw new Error();
				if (state) state.routingMode = mode;
				feedback('Settings saved');
			} catch (_) {
				feedback('Mode change failed.', true);
			} finally {
				modeChanging = false;
				requestInFlight = false;
				await refresh();
			}
		}

		async function updateStartupSettings(save, success, apply, revert) {
			if (settingsChanging || !state) return;
			settingsChanging = true;
			settingsStatus.hidden = true;
			display();
			try {
				if (!(await save())?.ok) throw new Error();
				if (state) apply(state);
				notice(settingsStatus, success);
			} catch (_) {
				revert?.();
				notice(settingsStatus, 'Settings failed', true);
			} finally {
				settingsStatus.hidden = false;
				settingsChanging = false;
				display();
				await refresh();
			}
		}

		for (const [control, key, save] of [
			[autoStart, 'autoStart', saveAutoStart],
			[autoConnect, 'autoConnect', saveAutoConnect]
		]) {
			control.addEventListener('change', () => {
				const enabled = control.checked;
				void updateStartupSettings(() => save(enabled), 'Settings saved',
					current => { current[key] = enabled; }, () => { control.checked = !enabled; });
			});
		}
		backgroundButton.addEventListener('click', () => {
			void updateStartupSettings(startBackground, 'Background service started.',
				current => { current.backgroundRunning = true; });
		});
		loginForm.addEventListener('submit', async event => {
			event.preventDefault();
			if (!secureLogin || !state || state.running || waitingLogin || state.loginState === 'pending') return;
			waitingLogin = true;
			submit.disabled = true;
			renderLoginState();
			try {
				if (!(await login(email.value.trim(), password.value))?.ok) throw new Error();
				state.loginState = 'pending';
			} catch (_) { state.loginState = 'failed'; }
			finally {
				password.value = '';
				waitingLogin = false;
				display();
			}
		});

		async function refresh() {
			if (requestInFlight) return;
			try {
				state = await status();
				if (state.running && state.controller && Date.now() >= nextNodesCheck) void loadNodes();
				if (state.ready && !loadedDevices) void loadDevices();
				if (state.wan && state.configured && Date.now() >= nextPlatformCheck) {
					nextPlatformCheck = Date.now() + 60000;
					platform().then(result => {
						if (typeof result?.available === 'boolean') platformAvailable = result.available;
						display();
					}).catch(() => {});
				} else if (!state.wan || !state.configured) {
					platformAvailable = null;
					nextPlatformCheck = 0;
				}
				if (expected !== null && state.running === expected) {
					feedback('');
					expected = null;
					pending = '';
				}
			} catch (_) {
				state = null;
			}
			if (expected !== null && Date.now() >= deadline) {
				expected = null;
				pending = '';
				feedback('The operation failed. Check the system log.', true);
			}
			display();
		}

		async function action(kind) {
			if (pending || !state) return;
			pending = kind;
			requestInFlight = true;
			const desired = !state.running;
			display();
			try {
				const response = await (kind === 'sync' ? sync() : desired ? start() : stop());
				if (!response || !response.ok) throw new Error('request rejected');
				if (kind === 'sync') {
					pending = '';
					notice(nodeStatus, 'Subscription sync requested.');
					clearMeasurements();
					nextNodesCheck = 0;
					renderNodes();
				} else {
					expected = desired;
					deadline = Date.now() + 20000;
					if (desired) feedback('Start requested. Waiting for the proxy.');
				}
			} catch (_) {
				pending = '';
				if (kind === 'sync') notice(nodeStatus, 'The operation failed. Check the system log.', true);
				else feedback('The operation failed. Check the system log.', true);
			} finally {
				requestInFlight = false;
			}
			await refresh();
		}

		proxyButton.addEventListener('click', () => action('proxy'));
		display();
		poll.add(refresh, 2);
		void refresh();

		function shortcut(title, icon, value, open) {
			const control = E('button', { type: 'button', 'class': 'fc-card fc-shortcut' }, [
				E('span', { 'class': 'fc-shortcut-icon fc-shortcut-' + icon, 'aria-hidden': 'true' }, E('i', {})),
				E('span', { 'class': 'fc-shortcut-text' }, [element('span', 'fc-label', label(title)), value]),
				E('span', { 'class': 'fc-chevron', 'aria-hidden': 'true' }, '›')
			]);
			control.addEventListener('click', open);
			return control;
		}

		const nodeHeading = E('h3', { id: 'fc-node-dialog-title' }, label('Choose node'));
		const nodeDialog = E('dialog', { 'class': 'fc-node-dialog', 'aria-labelledby': 'fc-node-dialog-title' }, [
			E('header', { 'class': 'fc-node-dialog-header' }, [
				E('div', { 'class': 'fc-card-heading' }, [
					nodeHeading, E('div', { 'class': 'fc-actions fc-heading-actions' }, [nodeUpdate, batchTest, closeNodes])
				]),
				nodeStatus
			]), nodeForm
		]);
		const nodeShortcut = shortcut('Choose node', 'node', homeNodeValue, () => {
			nodeDialogGeneration++;
			notice(nodeStatus, '');
			nodeDialog.showModal();
			const current = nodeGrid.querySelector('.fc-node-select[aria-pressed="true"]');
			if (current) {
				current.focus({ preventScroll: true });
				nodeForm.scrollTop += current.getBoundingClientRect().top - nodeForm.getBoundingClientRect().top;
			} else {
				nodeForm.scrollTop = 0;
				closeNodes.focus();
			}
		});
		function closeNodeDialog() {
			nodeDialog.close();
			nodeShortcut.focus({ preventScroll: true });
		}
		closeNodes.addEventListener('click', closeNodeDialog);
		nodeDialog.addEventListener('close', () => {
			if (!nodeDialog.open) nodeShortcut.focus({ preventScroll: true });
		});
		const accountShortcut = shortcut('Account', 'account', homeAccountValue, () => openPage('account', accountShortcut));
		const toolsButton = button('Tools & settings', 'fc-secondary');
		toolsButton.addEventListener('click', () => openPage('settings', toolsButton));

		const home = E('section', { 'class': 'fc-tv-home' }, [
			E('section', { 'class': 'fc-card fc-tv-plan', 'aria-label': label('Subscription') }, [quota]),
			E('div', { 'class': 'fc-tv-columns' }, [
				E('section', { 'class': 'fc-card fc-tv-connection', 'aria-label': label('LAN proxy') }, [
					proxyButton, connectionStatus, blockedHelp, message
				]),
				E('div', { 'class': 'fc-tv-controls' }, [
					E('section', { 'class': 'fc-card fc-tv-mode' }, [
						E('h3', {}, label('Routing mode')),
						E('div', { 'class': 'fc-mode-options', role: 'group', 'aria-label': label('Routing mode') }, modeButtons)
					]),
					nodeShortcut,
					accountShortcut,
					versionLine
				])
			])
		]);

		function subpage(title, content) {
			const back = button('Back to home', 'fc-secondary');
			back.addEventListener('click', () => openPage('home'));
			const heading = E('h3', { tabindex: '-1' }, label(title));
			return {
				heading,
				page: E('section', { 'class': 'fc-tv-subpage', hidden: true }, [
					E('div', { 'class': 'fc-card-heading fc-subpage-header' }, [heading, back]), ...content
				])
			};
		}

		const accountView = subpage('Account', [
			E('div', { 'class': 'fc-card' }, [
				account,
				E('dl', { 'class': 'fc-account-meta' }, [
					E('dt', {}, label('Last synced')), E('dd', {}, updated)
				]),
				signIn
			])
		]);
		const settingsView = subpage('Tools & settings', [
			E('section', { 'class': 'fc-card' }, [
				E('h3', {}, label('Settings')),
				E('div', { 'class': 'fc-settings-rows' }, [
					field('Language', languagePicker),
					field('Theme', themePicker),
					startupField('Start at boot', 'Start the background service when the router boots.', autoStart),
					startupField('Auto-connect', 'Connect the proxy when the background service starts.', autoConnect),
					E('div', { 'class': 'fc-actions fc-startup-actions' }, [backgroundButton]),
					settingsStatus
				])
			]),
			E('section', { 'class': 'fc-card fc-feature' }, [
				E('h3', {}, label('Device routing')),
				element('p', 'fc-description', label('Policies follow the IP address. Reserve a DHCP address for each device. Enter IPv6 addresses separately.')),
				deviceForm
			])
		]);
		function startupField(title, hint, control) {
			const hintId = 'fc-' + (control === autoStart ? 'autostart' : 'autoconnect') + '-hint';
			control.setAttribute('aria-label', label(title));
			control.setAttribute('aria-describedby', hintId);
			return E('label', { 'class': 'fc-check-field' }, [
				E('span', { 'class': 'fc-startup-label' }, [
					element('span', 'fc-label', label(title)),
					E('small', { id: hintId }, label(hint))
				]),
				control
			]);
		}
		let returnFocus;
		function openPage(page, source) {
			if (page === currentPage) return;
			if (source) returnFocus = source;
			currentPage = page;
			home.hidden = page !== 'home';
			accountView.page.hidden = page !== 'account';
			settingsView.page.hidden = page !== 'settings';
			if (page === 'home') returnFocus?.focus();
			else (page === 'account' ? accountView.heading : settingsView.heading).focus();
		}

		function applyTheme() {
			const preference = themePicker.value;
			root.dataset.theme = preference === 'auto' ? (systemTheme.matches ? 'dark' : 'light') : preference;
		}

		const root = E('div', { 'class': 'fc-router', lang: locale }, [
			E('link', { rel: 'stylesheet', href: L.resource('fastcat/router.css') + '?v=12' }),
			E('header', { 'class': 'fc-header' }, [
				E('img', { src: L.resource('fastcat/logo.png'), alt: '', width: 44, height: 44 }),
				E('h2', {}, 'FastCat Router'), network, toolsButton
			]),
			home, accountView.page, settingsView.page, nodeDialog
		]);
		applyTheme();
		return root;
	},
	handleSaveApply: null,
	handleSave: null,
	handleReset: null
});
