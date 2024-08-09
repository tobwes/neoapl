#!/bin/bash

# Copyright (C) 2024 Tobias Wessels
#
# This file is part of neoapl.
#
# neoapl is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program. If not, see <http://www.gnu.org/licenses/>.


key_length=$(
    awk 'BEGIN {
      key_length = 0
    }{	
      if ( /^#define/ && length($2) > key_length ) {
        key_length = length($2)
      }
    }
    END {
      print key_length
    }' $1
)   
awk '{
    if (NR==15) {
        print "Key length:", '$key_length' > "/dev/stderr";  # Debug output for skipped lines to stderr
    }
    if(/^\s*$/){
    } else if (/^#define/) {
        printf "#define %s %*s %s\n", $2, '$key_length'-length($2), "", $3
    } else {
        print $0;  # Print blank, comment, and include lines as is
    }
}' $1 >$2
