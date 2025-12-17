transcript on
if {[file exists rtl_work]} {
	vdel -lib rtl_work -all
}
vlib rtl_work
vmap work rtl_work

vlog -vlog01compat -work work +incdir+/home/harbhajan/Documents/ee224-project/parallel_solver {/home/harbhajan/Documents/ee224-project/parallel_solver/sine.v}
vlog -vlog01compat -work work +incdir+/home/harbhajan/Documents/ee224-project/parallel_solver {/home/harbhajan/Documents/ee224-project/parallel_solver/datapath.v}
vlog -vlog01compat -work work +incdir+/home/harbhajan/Documents/ee224-project/parallel_solver {/home/harbhajan/Documents/ee224-project/parallel_solver/update.v}
vlog -vlog01compat -work work +incdir+/home/harbhajan/Documents/ee224-project/parallel_solver {/home/harbhajan/Documents/ee224-project/parallel_solver/controller.v}
vlog -vlog01compat -work work +incdir+/home/harbhajan/Documents/ee224-project/parallel_solver {/home/harbhajan/Documents/ee224-project/parallel_solver/counter.v}
vlog -vlog01compat -work work +incdir+/home/harbhajan/Documents/ee224-project/parallel_solver {/home/harbhajan/Documents/ee224-project/parallel_solver/parallel_solver.v}
vlog -vlog01compat -work work +incdir+/home/harbhajan/Documents/ee224-project/parallel_solver {/home/harbhajan/Documents/ee224-project/parallel_solver/compute.v}
vlog -vlog01compat -work work +incdir+/home/harbhajan/Documents/ee224-project/parallel_solver {/home/harbhajan/Documents/ee224-project/parallel_solver/node.v}
vlog -vlog01compat -work work +incdir+/home/harbhajan/Documents/ee224-project/parallel_solver {/home/harbhajan/Documents/ee224-project/parallel_solver/initial_phase.v}

vlog -vlog01compat -work work +incdir+/home/harbhajan/Documents/ee224-project/parallel_solver {/home/harbhajan/Documents/ee224-project/parallel_solver/tb_parallel_solver.v}

vsim -t 1ps -L altera_ver -L lpm_ver -L sgate_ver -L altera_mf_ver -L altera_lnsim_ver -L cyclonev_ver -L cyclonev_hssi_ver -L cyclonev_pcie_hip_ver -L rtl_work -L work -voptargs="+acc"  tb_parallel_solver

add wave *
view structure
view signals
run -all
