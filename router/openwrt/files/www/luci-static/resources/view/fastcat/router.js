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
const login = routerCall('login', ['api', 'email', 'password', 'origin']);
const saveSettings = routerCall('settings', ['mode']);
const saveAutoStart = routerCall('autostart', ['enabled']);

const zh = {
	'LAN proxy': '局域网代理', 'Subscription': '套餐用量', 'Account': '账号',
	'Running': '运行中', 'Stopped': '已停止', 'Checking status': '正在读取状态',
	'Status unavailable': '暂时无法读取状态', 'Start proxy': '启动代理',
	'Stop proxy': '停止代理', 'Sync subscription': '同步订阅', 'Working…': '处理中…',
	'Start requested. Waiting for the proxy.': '已请求启动，正在等待代理生效。',
	'Proxy stopped.': '代理已停止。', 'Subscription sync requested.': '已请求同步订阅。',
	'The operation failed. Check the system log.': '操作失败，请查看系统日志。',
	'LAN devices use FastCat according to your routing rules.': '局域网设备按分流规则使用快猫。',
	'LAN devices are not using the FastCat proxy.': '当前局域网设备未通过快猫代理。',
	'Session saved': '已登录', 'Setup required': '待登录', 'Sign in again': '需要重新登录',
	'Network status': '网络状态', 'Platform online': '平台正常', 'Platform unavailable': '平台连接异常',
	'Checking platform': '正在检查平台', 'Node controls are starting.': '正在连接代理内核…', 'WAN route available': 'WAN 有路由', 'No WAN route': 'WAN 无路由',
	'Choose node': '节点选择', 'Node': '节点', 'Current node': '当前节点',
	'Start the proxy to choose a node.': '启动代理后即可选择节点。',
	'No selectable nodes': '暂无可选节点', 'Use node': '切换节点', 'Test latency': '测试延迟',
	'Node selected': '已切换节点', 'Latency unavailable': '无法测得延迟',
	'Device routing': '设备分流', 'LAN devices': '局域网设备', 'Enter an IP manually': '手动输入 IP',
	'Device IP': '设备 IP', 'Routing policy': '分流策略', 'Smart routing': '智能分流',
	'Use FastCat proxy': '全局代理', 'Direct': '直接连接', 'Apply policy': '应用策略',
	'Device policy saved': '设备策略已保存',
	'Policies follow the IP address. Reserve a DHCP address for each device. Enter IPv6 addresses separately.': '策略按 IP 地址匹配。建议为设备设置 DHCP 静态地址，IPv6 地址需单独添加。',
	'Sign in': '登录平台账号', 'Switch account': '切换账号', 'FastCat account': '快猫平台账号',
	'Email': '邮箱', 'Password': '密码', 'Platform API (HTTPS)': '平台 API（HTTPS）',
	'Subscription origin (optional)': '备用订阅地址（可选）',
	'Open LuCI over HTTPS to sign in.': '请通过 HTTPS 打开路由器管理页后登录。',
	'Open HTTPS sign-in': '打开 HTTPS 登录页',
	'Stop the proxy before changing accounts.': '切换账号前请先停止代理。',
	'Signing in and fetching your subscription…': '正在登录并拉取订阅…',
	'Account and subscription saved.': '账号和订阅已保存。',
	'Install the Router subscription keys before signing in.': '请先在路由器配置订阅解密密钥。',
	'Sign-in failed. Check your account, platform URL and subscription.': '登录未完成，请检查账号、平台地址和订阅。',
	'No subscription data yet': '暂无套餐数据', 'Remaining': '剩余流量',
	'Used': '已用', 'Total': '总量', 'Expires': '到期时间',
	'Last synced': '最近同步', 'Once a session is saved, you can refresh the subscription here.': '登录后可在此刷新订阅。',
	'Settings': '设置', 'Routing mode': '代理模式', 'Rule mode': '智能分流', 'Global mode': '全局代理',
	'Direct mode': '直接连接', 'Start at boot': '开机自启', 'Apply settings': '保存设置',
	'Settings saved': '设置已保存', 'Settings failed': '设置保存失败'
};

function label(text) {
	const language = document.documentElement.lang || navigator.language || '';
	return /^zh(?:[-_]|$)/i.test(language) ? (zh[text] || text) : _(text);
}

function element(tag, type, text) {
	return E(tag, { 'class': type }, text);
}

function formatBytes(bytes) {
	const units = ['B', 'KiB', 'MiB', 'GiB', 'TiB'];
	let unit = 0;
	while (bytes >= 1024 && unit < units.length - 1) {
		bytes /= 1024;
		unit++;
	}
	return new Intl.NumberFormat(undefined, { maximumFractionDigits: unit ? 2 : 0 }).format(bytes) + ' ' + units[unit];
}

function dateValue(seconds, includeTime) {
	const value = new Date(Number(seconds) * 1000);
	return Number(seconds) > 0 && Number.isFinite(value.getTime())
		? (includeTime ? value.toLocaleString() : value.toLocaleDateString())
		: '—';
}

function planView(raw) {
	let plan;
	try { plan = JSON.parse(raw || '{}') || {}; } catch (_) { plan = {}; }
	const complete = [plan.transfer_enable, plan.u, plan.d].every(value =>
		typeof value === 'number' && Number.isFinite(value) && value >= 0) && plan.transfer_enable > 0;
	if (!complete)
		return [element('p', 'fc-empty', label('No subscription data yet'))];
	const limit = plan.transfer_enable;
	const used = plan.u + plan.d;
	const remaining = Math.max(0, limit - used);
	const heading = plan.plan && typeof plan.plan.name === 'string' ? plan.plan.name : '';
	return [
		heading ? element('p', 'fc-plan-name', heading) : '',
		E('div', { 'class': 'fc-quota' }, [
			element('span', 'fc-label', label('Remaining')),
			element('strong', 'fc-quota-value', formatBytes(remaining))
		]),
		E('progress', { 'class': 'fc-progress', value: Math.min(used, limit), max: limit, 'aria-label': label('Used') }),
		E('dl', { 'class': 'fc-usage-meta' }, [
			E('div', {}, [E('dt', {}, label('Used')), E('dd', {}, formatBytes(used))]),
			E('div', {}, [E('dt', {}, label('Total')), E('dd', {}, formatBytes(limit))]),
			E('div', {}, [E('dt', {}, label('Expires')), E('dd', {}, dateValue(plan.expired_at, false))])
		])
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

		const badge = element('span', 'fc-state');
		const description = element('p', 'fc-description');
		const quota = element('div', 'fc-quota-content');
		const account = element('strong', 'fc-account-state');
		const updated = element('span', 'fc-value');
		const version = element('span', 'fc-version');
		const network = E('span', { 'class': 'fc-state fc-network', 'aria-label': label('Network status') });
		const nodeStatus = E('p', { 'class': 'fc-feedback', role: 'status' });
		const deviceStatus = E('p', { 'class': 'fc-feedback', role: 'status' });
		const loginStatus = E('p', { 'class': 'fc-feedback', role: 'status' });
		const nodePicker = E('select', { 'class': 'fc-input', hidden: true });
		const nodeGrid = E('div', { 'class': 'fc-node-grid' });
		const useNode = button('Use node', 'fc-primary');
		const checkDelay = button('Test latency', 'fc-secondary');
		const currentNode = element('p', 'fc-description');
		const nodeForm = E('div', { 'class': 'fc-form' }, [nodeGrid, nodePicker]);
		let nodeGroup = null;
		let nodesLoading = false;
		let nextNodesCheck = 0;
		let nextPlatformCheck = 0;
		let platformAvailable = null;
		const routingMode = E('select', { 'class': 'fc-input' }, [
			['rule', 'Rule mode'], ['global', 'Global mode'], ['direct', 'Direct mode']
		].map(([value, text]) => E('option', { value }, label(text))));
		const autoStart = E('input', { type: 'checkbox' });
		const settingsStatus = E('p', { 'class': 'fc-feedback', role: 'status' });
		const settingsButton = button('Apply settings', 'fc-primary', 'submit');
		const settingsForm = E('form', { 'class': 'fc-form fc-settings-form' }, [
			field('Routing mode', routingMode),
			E('label', { 'class': 'fc-check-field' }, [autoStart, element('span', 'fc-label', label('Start at boot'))]),
			E('div', { 'class': 'fc-actions' }, [settingsButton]), settingsStatus
		]);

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

		const api = input('url', { required: '', placeholder: 'https://example.com/api/v1' });
		const email = input('email', { required: '', autocomplete: 'username' });
		const password = input('password', { required: '', autocomplete: 'current-password', maxlength: 4096 });
		const origin = input('url', { placeholder: 'https://example.com' });
		const submit = button('Sign in', 'fc-primary', 'submit');
		const loginHelp = element('p', 'fc-description');
		const loginForm = E('form', { 'class': 'fc-form' }, [
			field('Email', email), field('Password', password), field('Platform API (HTTPS)', api),
			field('Subscription origin (optional)', origin), E('div', { 'class': 'fc-actions' }, [submit])
		]);
		const secureLogin = location.protocol === 'https:';
		const httpsPage = new URL(location.pathname, location.origin);
		httpsPage.protocol = 'https:';
		const signIn = E('details', { 'class': 'fc-login' }, [
			E('summary', {}, label('Sign in')), loginHelp,
			secureLogin ? '' : E('a', { href: httpsPage.href }, label('Open HTTPS sign-in')),
			loginForm, loginStatus
		]);
		let waitingLogin = false;
		const message = E('p', { 'class': 'fc-feedback', role: 'status' });
		const proxyButton = E('button', { 'class': 'fc-button fc-primary', type: 'button' });
		const syncButton = E('button', { 'class': 'fc-button fc-secondary', type: 'button' });

		function feedback(text, error) {
			message.textContent = label(text);
			message.classList.toggle('fc-error', !!error);
		}

		function display() {
			const running = state && state.running === true;
			const blocked = state && state.blocked === true;
			const configured = state && state.configured === true;
			badge.textContent = label(!state ? 'Status unavailable' : running ? 'Running' : 'Stopped');
			badge.classList.toggle('fc-online', running);
			description.textContent = label(running
				? 'LAN devices use FastCat according to your routing rules.'
				: state ? 'LAN devices are not using the FastCat proxy.' : 'Checking status');
			proxyButton.textContent = label(pending === 'proxy' ? 'Working…' : running ? 'Stop proxy' : 'Start proxy');
			syncButton.textContent = label(pending === 'sync' ? 'Working…' : 'Sync subscription');
			proxyButton.disabled = !state || !!pending || ((blocked || state.ready === false) && !running);
			syncButton.disabled = !configured || blocked || !!pending;
			account.textContent = label(!state ? 'Status unavailable' : blocked ? 'Sign in again' : configured ? 'Session saved' : 'Setup required');
			updated.textContent = dateValue(state && state.planUpdated, true);
			const networkText = !state ? 'Status unavailable' : !state.wan ? 'No WAN route'
				: !configured ? 'WAN route available' : platformAvailable === null ? 'Checking platform'
				: platformAvailable ? 'Platform online' : 'Platform unavailable';
			version.textContent = state && state.version ? 'v' + state.version : '';
			version.hidden = !version.textContent;
			network.textContent = label(networkText);
			network.classList.toggle('fc-online', networkText === 'Platform online' || networkText === 'WAN route available');
			network.classList.toggle('fc-network-warning', networkText === 'Platform unavailable' || networkText === 'No WAN route');
			signIn.querySelector('summary').textContent = label(configured && !blocked ? 'Switch account' : 'Sign in');
			const showLogin = secureLogin && state && !running;
			loginForm.hidden = !showLogin;
			loginHelp.textContent = !secureLogin ? label('Open LuCI over HTTPS to sign in.')
				: running ? label('Stop the proxy before changing accounts.') : '';
			submit.disabled = !showLogin || waitingLogin || state.loginState === 'pending';
			signIn.open = signIn.open || !!(state && (!configured || blocked));
			renderLoginState(state && state.loginState);
			nodeForm.hidden = !running || !nodeGroup;
			if (running && !state.controller)
				currentNode.textContent = label('Node controls are starting.');
			useNode.disabled = checkDelay.disabled = !nodeGroup || !running;
			if (!running) {
				nodeGroup = null;
				nextNodesCheck = 0;
				currentNode.textContent = label('Start the proxy to choose a node.');
			}
			deviceForm.hidden = !(state && state.ready);
			applyPolicy.disabled = !loadedDevices;
			settingsForm.hidden = !(state && state.configured);
			if (state && state.routingMode && document.activeElement !== routingMode) routingMode.value = state.routingMode;
			autoStart.checked = !!(state && state.autoStart);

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
				failed: 'Sign-in failed. Check your account, platform URL and subscription.'
			};
			if (waitingLogin) value = 'pending';
			notice(loginStatus, texts[value] || '', value === 'keys' || value === 'failed');
		}

		function renderNodes(preferred) {
			const group = nodeGroup;
			nodePicker.replaceChildren(...(group?.all || []).map(value => E('option', { value }, value)));
			nodePicker.value = group?.all?.includes(preferred) ? preferred : group?.now || group?.all[0] || '';
			nodeGrid.replaceChildren(...(group?.all || []).map(value => {
				const card = E('button', { type: 'button', 'class': 'fc-node-card' }, [
					E('span', { 'class': 'fc-node-radio', 'aria-hidden': 'true' }),
					E('span', { 'class': 'fc-node-card-body' }, [
						E('strong', {}, value),
						E('span', { 'class': 'fc-node-card-meta' }, value === group?.now ? label('Current node') : label('Use node'))
					])
				]);
				card.dataset.node = value;
				card.classList.toggle('fc-selected', value === nodePicker.value);
				return card;
			}));
			currentNode.textContent = group ? label('Current node') + ' · ' + (group.now || '—')
				: label('No selectable nodes');
			useNode.disabled = checkDelay.disabled = !nodePicker.value;
		}

		async function loadNodes() {
			if (nodesLoading) return;
			nodesLoading = true;
			nextNodesCheck = Date.now() + 15000;
			try {
				const payload = await nodes();
				if (!state || !state.running) return;
				const previous = nodeGroup;
				const candidate = nodePicker.value;
				const groups = Array.isArray(payload?.groups) ? payload.groups : [];
				nodeGroup = groups.find(group => group.name === '快猫') || groups[0] || null;
				nodeForm.hidden = !nodeGroup;
				renderNodes(previous?.name === nodeGroup?.name ? candidate : undefined);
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

		nodePicker.addEventListener('change', () => notice(nodeStatus, ''));
		nodeGrid.addEventListener('click', event => {
			const card = event.target.closest('.fc-node-card');
			if (!card) return;
			nodePicker.value = card.dataset.node || '';
			nodeGrid.querySelectorAll('.fc-node-card').forEach(item => item.classList.toggle('fc-selected', item === card));
			notice(nodeStatus, '');
		});
		useNode.addEventListener('click', async () => {
			const group = nodeGroup?.name, node = nodePicker.value;
			if (!group || !node) return;
			useNode.disabled = true;
			try {
				if (!(await selectNode(group, node))?.ok) throw new Error();
				notice(nodeStatus, 'Node selected');
				await loadNodes();
			} catch (_) { notice(nodeStatus, 'The operation failed. Check the system log.', true); }
			finally { useNode.disabled = !state?.running || !nodePicker.value; }
		});
		checkDelay.addEventListener('click', async () => {
			const group = nodeGroup?.name, node = nodePicker.value;
			if (!group || !node) return;
			checkDelay.disabled = true;
			try {
				const result = await testNode(group, node);
				if (group !== nodeGroup?.name || node !== nodePicker.value) return;
				const delay = Number(result?.delay);
				notice(nodeStatus, delay > 0 && Number.isFinite(delay) ? delay + ' ms' : 'Latency unavailable', !(delay > 0));
			} catch (_) { notice(nodeStatus, 'Latency unavailable', true); }
			finally { checkDelay.disabled = !state?.running || !nodePicker.value; }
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
		settingsForm.addEventListener('submit', async event => {
			event.preventDefault();
			settingsButton.disabled = true;
			try {
				if (!(await saveSettings(routingMode.value))?.ok) throw new Error();
				if (!(await saveAutoStart(autoStart.checked))?.ok) throw new Error();
				notice(settingsStatus, 'Settings saved');
				await refresh();
			} catch (_) { notice(settingsStatus, 'Settings failed', true); }
			finally { settingsButton.disabled = false; }
		});
		loginForm.addEventListener('submit', async event => {
			event.preventDefault();
			if (!secureLogin || !state || state.running || waitingLogin || state.loginState === 'pending') return;
			waitingLogin = true;
			submit.disabled = true;
			renderLoginState();
			try {
				if (!(await login(api.value.trim(), email.value.trim(), password.value, origin.value.trim()))?.ok) throw new Error();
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
					feedback(expected ? 'Running' : 'Proxy stopped.');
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
					feedback('Subscription sync requested.');
				} else {
					expected = desired;
					deadline = Date.now() + 20000;
					if (desired) feedback('Start requested. Waiting for the proxy.');
				}
			} catch (_) {
				pending = '';
				feedback('The operation failed. Check the system log.', true);
			} finally {
				requestInFlight = false;
			}
			await refresh();
		}

		proxyButton.addEventListener('click', () => action('proxy'));
		syncButton.addEventListener('click', () => action('sync'));
		display();
		poll.add(refresh, 2);
		void refresh();

		return E('div', { 'class': 'fc-router' }, [
			E('link', { rel: 'stylesheet', href: L.resource('fastcat/router.css') + '?v=7' }),
			E('div', { 'class': 'fc-header' }, [
				E('img', { src: L.resource('fastcat/logo.png'), alt: '', width: 48, height: 48 }),
				E('h2', {}, 'FastCat Router'), version, network
			]),
			E('section', { 'class': 'fc-hero', 'aria-labelledby': 'fc-proxy-title' }, [
				E('div', { 'class': 'fc-card-heading' }, [
					E('h3', { id: 'fc-proxy-title' }, label('LAN proxy')),
					badge
				]),
				description,
				E('div', { 'class': 'fc-actions' }, [proxyButton, syncButton]),
				message
			]),
			E('div', { 'class': 'fc-grid' }, [
				E('section', { 'class': 'fc-card', 'aria-labelledby': 'fc-plan-title' }, [
					E('h3', { id: 'fc-plan-title' }, label('Subscription')),
					quota
				]),
				E('section', { 'class': 'fc-card', 'aria-labelledby': 'fc-account-title' }, [
					E('h3', { id: 'fc-account-title' }, label('Account')),
					account,
					E('dl', { 'class': 'fc-account-meta' }, [
						E('dt', {}, label('Last synced')),
						E('dd', {}, updated)
					]),
					signIn
				])
			]),
			E('section', { 'class': 'fc-card fc-feature' }, [
				E('h3', {}, label('Choose node')), currentNode, nodeForm,
				E('div', { 'class': 'fc-actions' }, [useNode, checkDelay]), nodeStatus
			]),
			E('section', { 'class': 'fc-card fc-feature' }, [
				E('h3', {}, label('Settings')), settingsForm
			]),
			E('section', { 'class': 'fc-card fc-feature' }, [
				E('h3', {}, label('Device routing')),
				element('p', 'fc-description', label('Policies follow the IP address. Reserve a DHCP address for each device. Enter IPv6 addresses separately.')),
				deviceForm
			])
		]);
	},
	handleSaveApply: null,
	handleSave: null,
	handleReset: null
});
