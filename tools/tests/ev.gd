extends SceneTree
func _init():
	for night in [1,3,5]:
		var g:=Rules.new(); g.setup(0,{}); g.night=night; g.rng.seed=5; g.debt=1e9; g.cash=0
		var N:=30000; var w:=0; var sum:=0.0; var rat:=0; var jp:=0; var nm:=0; var k:={3:0,4:0,5:0}; var du:=0; var by:={}
		for i in N:
			g.new_grid(); var R:=g.runs(); var t:=0.0
			for r in R:
				if r[1]==Rules.RAT: rat+=1; continue
				t+=Rules.PAY[r[1]]*Rules.RUN_X[r[0].size()]; k[r[0].size()]+=1; by[r[1]]=by.get(r[1],0.0)+Rules.PAY[r[1]]*Rules.RUN_X[r[0].size()]/N
				if r[0].size()>=4 and r[1] in [4,9]: jp+=1
			if t>0: w+=1
			elif g.near_miss()>=0: nm+=1
			sum+=t; du+=int(g.count(Rules.DUCK)>=3)
		print("PASS " if 100.0*w/N > 38.0 and 100.0*w/N < 46.0 else "FAIL ", "night ", night, ": 38 to 46 of 100 spins win: ", 100.0*w/N)
		print("PASS " if sum/N > 4.2 and sum/N < 6.2 else "FAIL ", "night ", night, ": a plain spin is worth 4.2 to 6.2: ", sum/N)
		print("PASS " if 100.0*rat/N < 7.0 else "FAIL ", "night ", night, ": less than 7 rat lines in 100 spins: ", 100.0*rat/N)
		print(night," win ",100.0*w/N," ev ",sum/N," rats% ",100.0*rat/N," jp% ",100.0*jp/N," near% ",100.0*nm/N," duck% ",100.0*du/N," ",k,by)
	print("DONE")
	quit()
