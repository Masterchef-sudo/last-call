	for p in m.find_children("*", "ReflectionProbe", true, false):
		if p.position.z < -3.0: p.visible = false # may turn black in software Vulkan
	await at(Vector3(-0.1, 0.02, 1.2), Vector3(0.2, 1.3, -6.0)); await shot("in")
	await at(Vector3(-0.6, 0.02, -2.0), Vector3(3.6, 0.9, -4.6)); await shot("hall")
	await at(Vector3(4.0, 0.02, -5.0), Vector3(-1.5, 1.2, -3.2)); await shot("hall2")
	await at(Vector3(3.6, 0.62, 0.7), Vector3(5.0, 1.95, 0.7)); await shot("bar")
	await at(Vector3(1.0, 0.02, 5.2), Vector3(1.98, 1.1, 4.4)); await shot("guest")
	m.set_view("pool", 0.0); m.pool.sit(); await w(0.4); await shot("pool")
