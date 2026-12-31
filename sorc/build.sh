#!/bin/sh
# set -x 
set -e

#############################################################################
#                                                                             #
# Compiles source codes of nosofs, moves executables to exec and cleans up    #
#Usage:                                                                       #
# ./build.sh     - build executable with normal options                       #
# ./build.sh debug  - build executable with debug options                     #
#                                                                 June 2024   #
#                                                                             #
###############################################################################
#
# --------------------------------------------------------------------------- #
#HOMEnos=/lfs/h1/nos/nosofs/noscrub/$LOGNAME/packages/nosofs.v3.7.2

export HOMEnos=$(dirname $PWD)

# 1. Preparations - load required modules, set compilers, and set pathnames

BUILD_VERSION_FILE=$HOMEnos/versions/build.ver
if [ -f $BUILD_VERSION_FILE ]; then
 . $BUILD_VERSION_FILE
else
   echo " Build Version File $BUILD_VERSION_FILE does not exist **"
   exit
fi

export HOMEnos=${HOMEnos:-${PACKAGEROOT:?}/nosofs.${nosofs_ver:?}}

export SORCnos=$HOMEnos/sorc
export EXECnos=$HOMEnos/exec
export LIBnos=$HOMEnos/lib

module purge
printenv SHELL

module use -a $HOMEnos/modulefiles
module load intel_x86_64

if [ ! -s $EXECnos ]
then
  mkdir -p $EXECnos
fi

if [ ! -s $LIBnos ]
then
  mkdir -p $LIBnos
fi


# 2. Create all executions of nosofs framework (COMF) 
cd $SORCnos
fcodes=`ls -d nos*.fd | sed 's/\.fd//g'`
echo "fcodes: "
echo "$fcodes"

fcodes="
nos_creofs_wl_offset_correction
nos_ofs_adjust_tides
nos_ofs_met_file_search
nos_ofs_read_restart
nos_ofs_read_restart_fvcom
nos_ofs_reformat_ROMS_CTL
nos_ofs_rename
nos_ofs_residual_water_calculation
nos_ofs_create_forcing_nudg
nos_ofs_create_forcing_obc
nos_ofs_create_forcing_obc_fvcom
nos_ofs_create_forcing_obc_fvcom_gl
nos_ofs_create_forcing_obc_fvcom_nest
nos_ofs_create_forcing_obc_tides
nos_ofs_create_forcing_river
"

fcodes=""

failed='
nos_ofs_create_forcing_met
nos_ofs_create_forcing_met_fvcom
'

#ld: /mnt/nfs/fs1/save/environments/spack.v1.2.0/opt/spack/__spack_path_placeh/linux-x86_64_v3/g2-4.0.0-f4pcwrwc3xf44yychwf5ufwx3mbuqigg/lib64/libg2_4.a(g2jpc.F90.o): in function `jpcpack_':
#/tmp/patrick_tripp_tetratech_com/spack-stage/spack-stage-g2-4.0.0-f4pcwrwc3xf44yychwf5ufwx3mbuqigg/spack-src/src/g2jpc.F90:72:(.text+0x7): undefined reference to `g2c_jpcpackf'
#ld: /mnt/nfs/fs1/save/environments/spack.v1.2.0/opt/spack/__spack_path_placeh/linux-x86_64_v3/g2-4.0.0-f4pcwrwc3xf44yychwf5ufwx3mbuqigg/lib64/libg2_4.a(g2jpc.F90.o): in function `jpcunpack_':
#/tmp/patrick_tripp_tetratech_com/spack-stage/spack-stage-g2-4.0.0-f4pcwrwc3xf44yychwf5ufwx3mbuqigg/spack-src/src/g2jpc.F90:133:(.text+0x17): undefined reference to `g2c_jpcunpackf'
#ld: /mnt/nfs/fs1/save/environments/spack.v1.2.0/opt/spack/__spack_path_placeh/linux-x86_64_v3/g2-4.0.0-f4pcwrwc3xf44yychwf5ufwx3mbuqigg/lib64/libg2_4.a(g2png.F90.o): in function `pngpack_':
#/tmp/patrick_tripp_tetratech_com/spack-stage/spack-stage-g2-4.0.0-f4pcwrwc3xf44yychwf5ufwx3mbuqigg/spack-src/src/g2png.F90:71:(.text+0x7): undefined reference to `g2c_pngpackf'
#ld: /mnt/nfs/fs1/save/environments/spack.v1.2.0/opt/spack/__spack_path_placeh/linux-x86_64_v3/g2-4.0.0-f4pcwrwc3xf44yychwf5ufwx3mbuqigg/lib64/libg2_4.a(g2png.F90.o): in function `pngunpack_':
#/tmp/patrick_tripp_tetratech_com/spack-stage/spack-stage-g2-4.0.0-f4pcwrwc3xf44yychwf5ufwx3mbuqigg/spack-src/src/g2png.F90:132:(.text+0x17): undefined reference to `g2c_pngunpackf'
#ld: /mnt/nfs/fs1/save/environments/spack.v1.2.0/opt/spack/__spack_path_placeh/linux-x86_64_v3/g2-4.0.0-f4pcwrwc3xf44yychwf5ufwx3mbuqigg/lib64/libg2_4.a(g2aec.F90.o): in function `aecpack_':
#/tmp/patrick_tripp_tetratech_com/spack-stage/spack-stage-g2-4.0.0-f4pcwrwc3xf44yychwf5ufwx3mbuqigg/spack-src/src/g2aec.F90:74:(.text+0x7): undefined reference to `g2c_aecpackf'
#ld: /mnt/nfs/fs1/save/environments/spack.v1.2.0/opt/spack/__spack_path_placeh/linux-x86_64_v3/g2-4.0.0-f4pcwrwc3xf44yychwf5ufwx3mbuqigg/lib64/libg2_4.a(g2aec.F90.o): in function `aecunpack_':
#/tmp/patrick_tripp_tetratech_com/spack-stage/spack-stage-g2-4.0.0-f4pcwrwc3xf44yychwf5ufwx3mbuqigg/spack-src/src/g2aec.F90:132:(.text+0x17): undefined reference to `g2c_aecunpackf'


echo " FORTRAN codes found: "${fcodes}.f
if [ $# -eq 0 ]; then

  # nos_ofs_utility has to be compiled first because libnosutil.a is used by other Fortran codes	
#  cd $SORCnos/nos_ofs_utility.fd
#  make clean
#  make
#  result=$?
#  if [ $result -ne 0 ]; then
#    echo "ERROR building nos_ofs_utility.fd"
#    exit $result
#  else
#    echo "SUCCESS: nos_ofs_utility.fd built"
#  fi
#  make install
#  make clean

  for code in $fcodes ; do
    if [ $code != "nos_ofs_utility" ]; then	   
      echo ""
      echo ""
      echo "Creating $code "
      echo "-------------------------------------"
      echo "-------------------------------------"
      cd $SORCnos/${code}.fd
      make clean
      make 
      result=$?
      if [ $result -ne 0 ]; then
        echo "ERROR building ${code}.fd"
        exit $result
      else
        echo "SUCCESS: ${code}.fd built"
      fi
      make install
      make clean
    fi  
  done   
fi


# 3. Create all executions with debug for nosofs framework (COMF)
if [ "$1" = "debug" ]; then
#  nos_ofs_utility has to be compiled first because libnosutil.a is used by other Fortran codes
   cd $SORCnos/nos_ofs_utility.fd
   make clean
   make DEBUG=full
   make install
   make clean
   for code in $fcodes ; do
     if [ $code != "nos_ofs_utility" ]; then
       echo "Creating $code "
       cd $SORCnos/${code}.fd
       make clean
       make DEBUG=full
       make install
       make clean
     fi
   done
fi


# 4. Compile ocean models of ROMS-based OFS 
# cbofs, dbofs, tbofs,ciofs, gomofs, wcofs, wcofs_da, wcofs_free
cd $SORCnos/ROMS.fd
./COMPILE_ROMS.sh


# 5. Compile ocean models of FVCOM-based OFS
# leofs, lmhofs, loofs, lsofs, sfbofs,ngfos2, sscofs
#cd $SORCnos/FVCOM.fd
#./COMPILE_FVCOM.sh

